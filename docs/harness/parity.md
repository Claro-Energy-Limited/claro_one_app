---
title: "Parity: every piece of v2's harness, and the app's answer"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-23
---

# Parity: every piece of v2's harness, and the app's answer

The app works the way crm-v2 does (crm-v2 spec 20261222-1719 section 5.12). The bundle names v2's harness pieces in
`bundle/harness/v2-pieces.json`; each name has a row here with its app counterpart, or "not needed" and why. The docs
check fails on a name with no row, so a piece v2 adds shows up on the bundle pull request: add its row there.
"planned, task N3" means the counterpart is that task of the spec and is not built yet.

## Harness files
The files of `scripts/harness/` in v2.

| v2 piece | In the app |
|---|---|
| `bench-record.mjs` | planned, task N8: `tool/bench_record.dart`, start-up and smoothness on a real low-end phone |
| `check-remote.mjs` | not needed: the app has no check machine; GitHub runs every check |
| `check-remote.test.mjs` | not needed: tests the check machine, which the app does not have |
| `commit-gate.mjs` | not needed: the GitHub gate replaces it (required checks and the owner's approval); local git hooks in `.githooks/` |
| `docs-check.mjs` | `tool/check.dart docs` |
| `docs-index.mjs` | planned, task N1: the same docs index, from the shared core |
| `eval-screen.ts` | not needed: the owner checks screens by hand; an app screen reviewer is parked |
| `eval/` | not needed: the fixtures of the screen evaluator, which the app does not have |
| `fingerprint.mjs` | planned, task N7: the review lenses are chosen by what a change touches |
| `flakes.mjs` | `tool/flakes.dart`, run by the `test` check |
| `guard-bash.mjs` | planned, task N3: the same command guard, with the mobile production list |
| `guard-edit.mjs` | planned, task N3: the same edit guard; task N5 checks locked documents on GitHub too |
| `lib.mjs` | not needed: helpers of v2's scripts; the app's checks share theirs inside `tool/check.dart` |
| `local-db.d.mts` | not needed: the app has no server database |
| `local-db.mjs` | not needed: the app has no server database |
| `local-stack-guard.mjs` | not needed: guards v2's screen evaluator, which the app does not have |
| `local-stack-guard.test.mjs` | not needed: tests that guard |
| `no-rerun.json` | `neverRerun` in `tool/flakes.dart`: an allow-list, stricter than a list of kinds ([flaky tests](README.md#flaky-tests)) |
| `pipeline.mjs` | planned, task N1: the same plan fields, from the shared core |
| `plan-fields.mjs` | planned, task N1: the same plan fields, from the shared core |
| `plan-status.mjs` | planned, task N1: the app's own status page |
| `plan-status.test.mjs` | planned, task N1: comes with the status page |
| `portable.test.mjs` | not needed: v2 tests the shared core before the bundle carries it |
| `portable/` | planned, tasks N1, N2, N3 and N7: the shared core arrives in the bundle |
| `post-edit.mjs` | planned, task N3: the same after-edit hook |
| `pre-commit.mjs` | `.githooks/pre-commit`, which runs `tool/check.dart pre-commit` |
| `production-pattern.mjs` | planned, task N3: the mobile production list |
| `review-record.mjs` | not needed: no commit gate reads the record; the owner reads `docs/reviews/` and approves |
| `run-checks.mjs` | `tool/check.dart` (GitHub runs it on the exact code merged, so no stamp) |
| `scale-tests.mjs` | not needed: the app has no server-sized load tests; speed is measured on a phone (task N8) |
| `scan-secrets.test.mjs` | `tool/selftest.dart`: its secrets seeds |
| `scan-verify.mjs` | `tool/check.dart release-security`, with the analyzer |
| `secret-scan.mjs` | `tool/check.dart secrets` (gitleaks) |
| `selftest-gate.mjs` | `tool/selftest.dart` |
| `selftest-leftovers.mjs` | not needed: the app has no test database to clean |
| `selftest-pipeline.mjs` | planned, task N1: comes with the plan check |
| `session-start.mjs` | planned, tasks N1 and N3: says where work stands at the start of a session |
| `skill-router.mjs` | planned, task N2: the same hook, the app's routes |
| `skill-routes.json` | planned, task N2: `tool/skill-routes.json` |
| `start-session.mjs` | `tool/start.dart` (installs the hooks today; task N3 adds the rest) |
| `task-worktree.mjs` | not needed: no database per task (spec 1719 section 3), and plain `git worktree` serves parallel builds |
| `tee-run.mjs` | `flutter test --file-reporter`, read by `tool/flakes.dart` |
| `test-servers-check.mjs` | not needed: the app's tests start no database server |
| `tree-stamp.mjs` | not needed: GitHub checks the merge result itself |
| `verify-commits.mjs` | `tool/check.dart spec` and the required checks on the merge result |

`scan:code` follow-up, not built: the store's `.aab` is not inspected itself. `release.yml` runs the source-side
check before it builds it; reading the `.aab` needs Google's `bundletool`.

## Claude hooks
`Event:script` of `.claude/settings.json`.

| v2 piece | In the app |
|---|---|
| `PostToolUse:post-edit.mjs` | planned, task N3: the same after-edit hook |
| `PreToolUse:guard-bash.mjs` | planned, task N3: the command guard |
| `PreToolUse:guard-edit.mjs` | planned, task N3: the edit guard |
| `SessionStart:session-start.mjs` | planned, task N3 |
| `UserPromptSubmit:skill-router.mjs` | planned, task N2 |

## Agents
`.claude/agents/`.

| v2 piece | In the app |
|---|---|
| `ai-engineer` | not needed: the app has no AI feature of its own |
| `c4-code` | not needed: the architecture is drawn by hand, one page per feature |
| `c4-component` | not needed: as c4-code |
| `c4-container` | not needed: as c4-code |
| `c4-context` | not needed: as c4-code |
| `cloud-architect` | not needed: the app runs no cloud service; v2 does |
| `code-reviewer` | `app-reviewer` (`.claude/agents/app-reviewer.md`); task N7 adds its lenses |
| `database-architect` | not needed: v2 owns the data; the app's local store is judged by the offline-data lens in `.claude/agents/app-reviewer.md` (task N7 moves it to a settings file) |
| `impeccable-asset-producer` | not needed: the app builds from the shared Claro components and tokens |
| `impeccable-documenter` | not needed: the design system comes from v2's tokens |
| `impeccable-finish-reviewer` | not needed: the owner checks screens by hand |
| `impeccable-manual-edit-applier` | not needed: edits copy on live web pages |
| `incident-responder` | not needed: incidents are handled in v2; a bad release is halted (task N9) |
| `kubernetes-architect` | not needed: the app runs on phones, not clusters |
| `observability-engineer` | not needed: crash and freeze limits are part of the release path (task N9) |
| `screen-evaluator` | not needed: off in v2 too; an app screen reviewer is parked |
| `security-auditor` | planned, task N2: installed pinned |
| `spec-reviewer` | planned, task N7: `app-spec-reviewer` |
| `threat-modeling-expert` | planned, task N2: installed pinned |

## Package scripts
The scripts of `package.json`.

| v2 piece | In the app |
|---|---|
| `api:generate` | planned, task B1 (spec 1645, with the bundle): the app's API client is generated from the bundle's description |
| `api:lint` | not needed: v2 lints the API description before the bundle carries it |
| `api:openapi` | not needed: v2 writes the API description; the app reads it from the bundle |
| `api:publish` | not needed: v2 publishes its API |
| `app:bundle` | not needed: v2 writes the bundle; `tool/check.dart bundle` checks what arrived |
| `bench:access` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:access-screens` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:audit` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:files` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:forms` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:identity` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:identity-password` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:jobs` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:journeys` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:notifications` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:notifications-caps` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:numbers` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:places` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:projects` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:record` | planned, task N8: `tool/bench_record.dart` |
| `bench:rules` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:sites` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `bench:webbundle` | `tool/check.dart size`, the app's size budget |
| `bench:workforce` | not needed: times a v2 server module; the app's speed is measured on a phone (task N8) |
| `boundaries` | `tool/check.dart imports` |
| `boundaries:gen` | not needed: the import rules are one hand-written file, `tool/import_rules.yaml` |
| `boundaries:selftest` | `tool/selftest.dart imports` |
| `check` | `tool/check.dart pre-commit` and `pre-push` |
| `check:full` | `tool/check.dart all` |
| `check:remote` | not needed: the app has no check machine |
| `db:status` | not needed: no server database |
| `db:up` | not needed: no server database |
| `dev:first-admin` | not needed: people are set up in v2 |
| `dev:google` | not needed: sign-in is v2's; the app uses it |
| `docs:check` | `tool/check.dart docs` |
| `eval:screen` | not needed: the owner checks screens by hand |
| `fingerprint` | planned, task N7 |
| `format` | `dart format`, checked by `tool/check.dart format` |
| `harness:selftest:db` | not needed: no test database |
| `identity:recent-rule` | not needed: v2's server has this; the app has no server |
| `jobs:migration` | not needed: v2's server has this; the app has no server |
| `lint` | `tool/check.dart analyze` |
| `lint:sql` | not needed: no SQL of the server's kind; `tool/check.dart drift` only checks that `drift_schemas/` exists beside a database; migration tests come with the first database task |
| `notifications:capture-sms` | not needed: v2's server sends the messages and captures them for its own tests; the app sends none |
| `plan:status` | planned, task N1 |
| `scan:code` | `tool/check.dart release-security`, with the analyzer |
| `scan:deps` | `OSV-Scanner` on `pubspec.lock` (CI job `vulnerabilities`) |
| `scan:secrets` | `tool/check.dart secrets` |
| `session:start` | `dart run tool/start.dart` (task N3 adds the rest) |
| `storybook` | `widgetbook/`, the component catalogue, previewed per pull request by `.github/workflows/preview.yml` |
| `task:worktree` | not needed: no database per task (spec 1719 section 3), and plain `git worktree` serves parallel builds |
| `test` | `tool/check.dart test` |
| `typecheck` | `tool/check.dart analyze` |
| `verify:commits` | `tool/check.dart spec` and the required checks on the merge result |

## Copied from v2 by hand, not through the bundle
`docs/architecture/assets/architecture.css` and `architecture.js` are a fork of crm-v2's files of the same names in its
`docs/architecture/assets/` (compared at crm-v2 commit d07a093). The bundle does not carry them, so nothing flags a
change in v2's: compare them when v2's look changes. What differs here:
- both: the header comment;
- `architecture.js`: no as-built / target switch, so every diagram is drawn at once; Mermaid runs with
  `securityLevel: "strict"`;
- `architecture.css`: no switch styles and no `table.matrix` block (v2's grid of who hears whose events).
