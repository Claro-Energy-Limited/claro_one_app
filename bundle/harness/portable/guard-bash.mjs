// PreToolUse hook (Bash): pushes and commits need the user's OK; anything aimed at production is refused outright; the
// git hooks may not be skipped or re-pointed; a commit is secret-scanned first. Part of the portable core: run as it is,
// it guards the git checkout it is started in.
import { execFileSync } from 'node:child_process';
import { basename, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isMain, onHookInput, repoRoot } from './hook.mjs';
import { PRODUCTION_PATTERN } from './production-pattern.mjs';

/**
 * What the guard says about the command `cmd`: `{ decision: 'deny' | 'ask', reason }`, or null to say nothing.
 * `project` is the repo's name, `production` the pattern of a command against production, and `scanBeforeCommit` returns
 * why a commit must not be made (the secret scan's words), or nothing.
 */
export function judgeBashCommand(cmd, { project, production = PRODUCTION_PATTERN, scanBeforeCommit }) {
  const say = (decision, reason) => ({ decision, reason });
  if (production.test(cmd)) return say('deny', `Commands against production are not run by the AI in ${project}. Ask the user to run it, with a dry run first.`);
  // The commit gate lives in git hooks; skipping or re-pointing them is how it would be bypassed.
  // Judged per command segment, so `git commit ... && git log -n 3` is not mistaken for a skip, while
  // bundled short flags (`-nm`) and any hooksPath other than exactly .githooks are caught.
  const segments = cmd.split(/&&|\|\||[;|\n]/);
  const skipsHooks = segments.some(
    (s) => /\bgit\b.*\b(commit|merge|rebase|cherry-pick|am|push)\b/.test(s) && /(--no-verify\b|\s-[a-zA-Z]*n[a-zA-Z]*(?=\s|$))/.test(s.replace(/\b(git|commit|merge|rebase|cherry-pick|am|push)\b/g, '')),
  );
  const repointsHooks = /core\.hooksPath(?![\s=]+["']?\.githooks["']?(\s|$))/i.test(cmd);
  if (skipsHooks || repointsHooks) return say('deny', 'Skipping or re-pointing the git hooks bypasses the commit gate. Fix what the gate reports instead.');
  if (/\bgit\s+push\b/.test(cmd)) return say('ask', 'Pushing needs the user\'s OK.');
  if (/\bgit\s+commit\b/.test(cmd)) {
    // A guard set up without the scan refuses the commit, rather than crash and let it through unscanned.
    const refused = typeof scanBeforeCommit === 'function' ? scanBeforeCommit() : 'The secret scan is not set up for this guard, so no commit is made.';
    return refused ? say('deny', refused) : say('ask', 'Commit only when the user asked for it.');
  }
  if (/\bgit\s+(reset\s+--hard|clean\s+-[a-z]*f|push\s+[^\n]*--force)/.test(cmd)) return say('ask', 'Destructive git command: confirm with the user.');
  return null;
}

/** Runs the secret scan script at `script` in `root`: why it failed, or nothing. */
export function secretScanRefusal(script, root) {
  try {
    execFileSync(process.execPath, [script], { cwd: root, stdio: ['ignore', 'pipe', 'pipe'] });
    return null;
  } catch (e) {
    return e.stderr?.toString() || 'Secret scan failed.';
  }
}

/** The hook itself: reads the command from stdin and answers in Claude Code's form. */
export function runBashGuard(options) {
  onHookInput((payload) => {
    const verdict = judgeBashCommand(payload.tool_input?.command ?? '', options);
    if (verdict) {
      process.stdout.write(
        JSON.stringify({ hookSpecificOutput: { hookEventName: 'PreToolUse', permissionDecision: verdict.decision, permissionDecisionReason: verdict.reason } }),
      );
    }
    process.exit(0);
  });
}

if (isMain(import.meta.url)) {
  const root = repoRoot();
  runBashGuard({ project: basename(root), scanBeforeCommit: () => secretScanRefusal(join(dirname(fileURLToPath(import.meta.url)), 'secret-scan.mjs'), root) });
}
