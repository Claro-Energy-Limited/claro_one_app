// What the scripts of the portable core share: reading a Claude Code hook's input, telling whether a file was run (and
// not imported), and finding the repo it runs in. Needs only Node and git.
import { execFileSync } from 'node:child_process';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

// Every Claude Code hook gets one JSON object on stdin. Unreadable input means "not for us": the
// hook steps aside (exit 0) rather than block the user's work over a harness fault.
export function onHookInput(handle) {
  let input = '';
  process.stdin.on('data', (c) => (input += c));
  process.stdin.on('end', () => {
    let payload;
    try {
      payload = JSON.parse(input);
    } catch {
      process.exit(0);
    }
    handle(payload ?? {});
  });
}

/** Whether the module at `url` is the script Node was asked to run. */
export const isMain = (url) => Boolean(process.argv[1]) && resolve(fileURLToPath(url)) === resolve(process.argv[1]);

/** The root of the git checkout `dir` is in; `dir` itself when git cannot say. */
export function repoRoot(dir = process.cwd()) {
  try {
    return resolve(execFileSync('git', ['rev-parse', '--show-toplevel'], { cwd: dir, stdio: ['ignore', 'pipe', 'ignore'] }).toString().trim());
  } catch {
    return resolve(dir);
  }
}
