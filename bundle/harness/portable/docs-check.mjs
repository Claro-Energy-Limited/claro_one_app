// The front matter, link and locked-document rules of a planning document. Part of the portable core: run as it is,
//   node docs-check.mjs [file ...]
// checks the given documents, or every .md under docs/ of the checkout it is started in, and the architecture pages
// (docs/templates/ and INDEX.md are left out: templates hold placeholders by design). Exit 2 = problems (stderr says how
// to fix).
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { isMain, repoRoot } from './hook.mjs';

export const STATUSES = ['draft', 'in-review', 'approved', 'accepted', 'superseded', 'active', 'done'];
// A document in one of these statuses is the contract; the AI may not edit it (lockedDocumentRefusal).
export const LOCKED = ['approved', 'accepted'];
// A superseded record names what replaced it: "superseded by ADR <id>" or, when only part of it
// was replaced, "superseded in part by ADR <id>". Superseded records are history, so locked too.
const SUPERSEDED = /^superseded( in part)? by (ADR|spec) \d{8}-\d{4}$/;
export const isAllowedStatus = (s) => STATUSES.includes(s) || SUPERSEDED.test(s);
export const isLockedStatus = (s) => LOCKED.includes(s) || s === 'superseded' || SUPERSEDED.test(s ?? '');

export function parseFrontmatter(text) {
  const m = /^---\r?\n([\s\S]*?)\r?\n---\r?\n?/.exec(text);
  if (!m) return null;
  const data = {};
  for (const line of m[1].split(/\r?\n/)) {
    const kv = /^([A-Za-z_][\w-]*):\s*(.*)$/.exec(line);
    if (kv) data[kv[1]] = kv[2].replace(/^["']|["']$/g, '').trim();
  }
  return data;
}

/** What is wrong with a document's front matter (`fm` as parseFrontmatter gives it; null when it has none). */
export function frontMatterProblems(fm) {
  if (!fm) return ['missing front matter. Start the file with:\n---\ntitle: <title>\nstatus: draft\nowner: <name>\nreviewed: YYYY-MM-DD\n---'];
  const problems = [];
  for (const key of ['title', 'status', 'owner', 'reviewed']) {
    if (!fm[key]) problems.push(`front matter is missing "${key}". Required keys: title, status, owner, reviewed.`);
  }
  if (fm.status && !isAllowedStatus(fm.status)) {
    problems.push(`status "${fm.status}" is not allowed. Use one of: ${STATUSES.join(', ')}, or "superseded [in part] by ADR <id>".`);
  }
  if (fm.reviewed && !/^\d{4}-\d{2}-\d{2}$/.test(fm.reviewed)) {
    problems.push(`reviewed "${fm.reviewed}" must be a date as YYYY-MM-DD.`);
  }
  return problems;
}

/** Relative links of a markdown text must resolve, or the docs stop being a reliable map. A leading / means `root`. */
export function linkProblems(text, file, root) {
  const problems = [];
  const linkRe = /\[[^\]]*\]\(([^)\s]+)\)/g;
  let m;
  while ((m = linkRe.exec(text))) {
    const target = m[1];
    if (/^(https?:|mailto:|#)/.test(target)) continue;
    const path = target.split('#')[0];
    if (!path) continue;
    const abs = path.startsWith('/') ? join(root, path) : resolve(dirname(file), path);
    if (!existsSync(abs)) problems.push(`broken link "${target}". Fix the path (relative to this file) or remove the link.`);
  }
  return problems;
}

/** A link or src inside an HTML page must resolve too. */
export function htmlLinkProblems(text, file) {
  const problems = [];
  const re = /\b(?:href|src)\s*=\s*"([^"]+)"/g;
  let m;
  while ((m = re.exec(text))) {
    const target = m[1];
    if (/^(https?:|mailto:|#|data:|javascript:)/.test(target)) continue;
    const path = target.split('#')[0].split('?')[0];
    if (!path) continue;
    if (!existsSync(resolve(dirname(file), path))) problems.push(`broken link "${target}". Fix the path (relative to this page) or remove it.`);
  }
  return problems;
}

/** Why the AI may not edit the document `name` whose text is `text`, or null when it may. */
export function lockedDocumentRefusal(name, text) {
  const status = parseFrontmatter(text)?.status;
  if (!isLockedStatus(status)) return null;
  return (
    `${name} is "${status}", so it is the agreed contract and may not be edited by the AI. ` +
    'Write an amendment or a new superseding document, or ask the user to reopen it (status: draft).'
  );
}

// Which documents are read. Generated or template files are not: templates hold placeholders by design.
const SKIP_DIRS = ['templates']; // directly under docs/
const SKIP_FILES = ['INDEX.md'];

/** Whether the document at `path` (from the repo's root, with /) is left out. */
export const isSkippedDoc = (path) => SKIP_DIRS.some((d) => path.startsWith(`docs/${d}/`)) || SKIP_FILES.includes(path.split('/').pop());

/** Whether `path` (from the repo's root, with /) is a drawn architecture page. */
export const isArchitecturePagePath = (path) => path.startsWith('docs/architecture/') && path.endsWith('.html');

/** Every file under `dir`; the skipped folders are not entered when `dir` is the repo's docs folder `docs`. */
export function walkFiles(dir, docs, out = []) {
  if (!existsSync(dir)) return out;
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) {
      if (dir === docs && SKIP_DIRS.includes(name)) continue;
      walkFiles(p, docs, out);
    } else out.push(p);
  }
  return out;
}

/** What is wrong with one document, each line naming it relative to `root`. */
function documentProblems(file, root) {
  const text = readFileSync(file, 'utf8');
  let found;
  if (file.endsWith('.html')) found = htmlLinkProblems(text, file);
  else {
    const fm = parseFrontmatter(text);
    found = [...frontMatterProblems(fm), ...(fm ? linkProblems(text, file, root) : [])];
  }
  return found.map((p) => `${relative(root, file).split(sep).join('/')}: ${p}`);
}

if (isMain(import.meta.url)) {
  const root = repoRoot();
  const given = process.argv.slice(2).map((a) => resolve(a));
  const fromRoot = (f) => relative(root, f).split(sep).join('/');
  const docs = join(root, 'docs');
  const read = (f) => (f.endsWith('.md') || isArchitecturePagePath(fromRoot(f))) && !isSkippedDoc(fromRoot(f));
  const files = given.length ? given : walkFiles(docs, docs).filter(read);
  // A named document that is not there is a problem, not nothing to check.
  const problems = files.flatMap((f) => (existsSync(f) ? documentProblems(f, root) : [`${fromRoot(f)}: no such file.`]));
  if (problems.length) {
    process.stderr.write(`Docs check failed (${problems.length}):\n- ${problems.join('\n- ')}\n`);
    process.exit(2);
  }
  if (!given.length) process.stdout.write(`Docs check passed (${files.length} files).\n`);
}
