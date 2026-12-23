// Scans a change for secrets. Exit 2 = found (stderr says where).
//   node secret-scan.mjs             what is staged for commit (a pre-commit hook)
//   node secret-scan.mjs --working   the whole working change against HEAD, new files included (the checks)
// Part of the portable core: run as it is, it scans the git checkout it is started in. A repo with files of its own to
// leave unread (vendored documents with example keys) calls runSecretScan with a `skip`.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { isMain, repoRoot } from './hook.mjs';

const BAD_FILES = /(^|\/)(\.env(\..*)?|.*\.pem|.*\.p12|.*\.key|credentials\.json|service-account.*\.json|.*-sa-key\.json)$/i;
const PATTERNS = [
  ['private key block', /-----BEGIN (RSA |EC |OPENSSH |PGP )?PRIVATE KEY-----/],
  ['GCP service account key', /"private_key_id"\s*:\s*"[0-9a-f]{20,}"/],
  ['Anthropic API key', /sk-ant-[A-Za-z0-9_-]{20,}/],
  ['OpenAI-style key', /\bsk-[A-Za-z0-9]{32,}\b/],
  ['AWS access key', /\bAKIA[0-9A-Z]{16}\b/],
  ['Google API key', /\bAIza[0-9A-Za-z_-]{35}\b/],
  ['GitHub token', /\bgh[pousr]_[A-Za-z0-9]{36,}\b/],
  ['Slack token', /\bxox[baprs]-[A-Za-z0-9-]{10,}\b/],
  ['connection string with password', /\b(postgres(ql)?|mysql|mongodb(\+srv)?):\/\/[^\s:@/]+:[^\s@/]{4,}@/],
  ['JWT', /\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}/],
];

/**
 * Problems found in `files`; `addedOf(file)` gives the text the change adds to it. With `strict`, a file whose text
 * cannot be read is itself a problem: a check must not pass on a file it did not scan (the commit hook steps aside).
 * A file `skip(file)` names is still refused by its name, and its text is not read.
 */
export function findSecrets(files, addedOf, strict = false, skip = () => false) {
  const found = [];
  for (const f of files) {
    if (BAD_FILES.test(f)) found.push(`${f}: this kind of file must never be committed`);
    if (skip(f)) continue;
    let added = '';
    try {
      added = addedOf(f);
    } catch (e) {
      if (strict) found.push(`${f}: could not be read, so it was not scanned (${String(e.message).split('\n')[0]})`);
      continue;
    }
    for (const [name, re] of PATTERNS) if (re.test(added)) found.push(`${f}: looks like a ${name}`);
  }
  return found;
}

const addedLines = (diff) => diff.split('\n').filter((l) => l.startsWith('+') && !l.startsWith('+++')).join('\n');
// A name from git is a literal path, never a git path pattern (--literal-pathspecs on the per-file diff).
// File names come from git NUL-separated (-z): a quoted name (non-ASCII, a space) would not open. Renames are split
// into a delete and an add (--no-renames), so a renamed file is scanned as the new file it is.
const names = (out) => out.split('\0').filter(Boolean);
// Everything but deletions (--diff-filter=d): a file whose type changed (a link replaced by a real file) is scanned too.
const CHANGED = ['--name-only', '-z', '--no-renames', '--diff-filter=d'];
const gitIn = (root) => (args) => execFileSync('git', args, { cwd: root, stdio: ['ignore', 'pipe', 'ignore'] }).toString();

/** What is staged for commit (a pre-commit hook). */
function staged(root, skip) {
  const git = gitIn(root);
  return findSecrets(names(git(['diff', '--cached', ...CHANGED])), (f) => addedLines(git(['--literal-pathspecs', 'diff', '--cached', '-U0', '--no-renames', '--', f])), false, skip);
}

/** The whole working change against HEAD: staged, unstaged and new files (the checks, before any stamp or review). */
function working(root, skip) {
  const git = gitIn(root);
  const tracked = names(git(['diff', ...CHANGED, 'HEAD']));
  const untracked = names(git(['ls-files', '-z', '--others', '--exclude-standard']));
  return findSecrets([...tracked, ...untracked], (f) => (untracked.includes(f) ? readFileSync(join(root, f), 'utf8') : addedLines(git(['--literal-pathspecs', 'diff', '-U0', '--no-renames', 'HEAD', '--', f]))), true, skip);
}

/** The command line of the scan over the checkout at `root`: says what it found and sets the exit code. */
export function runSecretScan({ root, skip }) {
  const whole = process.argv.includes('--working');
  let found = [];
  try {
    found = whole ? working(root, skip) : staged(root, skip);
  } catch (e) {
    // The commit hook steps aside when git cannot answer; a check must not pass on a scan that did not run.
    if (!whole) process.exit(0);
    process.stderr.write(`Secret scan could not read the change (${e.message}).\n`);
    process.exit(1);
  }
  if (found.length) {
    process.stderr.write(
      `Secret scan ${whole ? 'found a problem in this change' : 'blocked the commit'}:\n- ${found.join('\n- ')}\n${whole ? 'Remove it' : 'Unstage it (git restore --staged <file>)'}, keep secrets in Secret Manager or an untracked .env, and rotate any real key that was exposed.\n`,
    );
    process.exit(2);
  }
  if (whole) process.stdout.write('Secret scan: nothing found in the working change.\n');
}

if (isMain(import.meta.url)) runSecretScan({ root: repoRoot() });
