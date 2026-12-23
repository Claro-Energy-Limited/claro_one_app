---
title: "Harness changelog"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-23
---

# Harness changelog

Each entry: date, the mistake or need, the check or guide it became, and the file. A mistake made twice becomes a
check; when a new model ships, each check is re-tested.

- 2026-12-22 (PRs #1 and #2): two lessons became guides, not checks. A review names the line in the file, not in the
  diff (`.claude/agents/app-reviewer.md`, "Lines are file lines"); the git hooks are committed executable
  ([README.md](README.md#changing-the-harness)).
- 2026-12-22 (PR #7): the app's layer rules (screens, data, domain, features) were held by review alone, and the
  first version of the check still let a screen import `http`, `sqlite3` or `drift_flutter`. Became the `imports`
  check, with the storage and network packages in its rules, and a failure for a rule that matches no file.
  File: `tool/import_rules.yaml` (run by `tool/import_rules.dart`).
- 2026-12-22 (PR #8): Widgetbook's `appBuilder` was written but not passed, and the test passed only because the start
  screen needed nothing from it. Became a test that asks for what the app's shell gives every screen, through each
  use-case. File: `widgetbook/test/catalogue_test.dart`.
- 2026-12-23 (PR #9): the gitleaks allowance for the bundle manifest let any 64-hex value through under a name the
  bundle check never read, or under a repeated name. Became the manifest-shape rule: only the names, values and
  layout crm-v2 writes. File: `tool/check.dart` (`manifestShape`); the allowance is in `.gitleaks.toml`.
- 2026-12-23 (PR #9): two self-test seeds were random, and gitleaks skips a value holding one of its stop words, so
  the self-test failed about 1 run in 75 with no defect. Became fixed seed values, each checked once to be found.
  A self-test seed is never random where the tool under test can skip it. File: `tool/selftest.dart`.
- 2026-12-23: built what keeps this list and the map true (crm-v2 spec 20261222-1719, N10): the architecture pages
  and their docs check, the flaky-test rule, and the parity list with its check. Files: `tool/check.dart`,
  `tool/flakes.dart`, `docs/architecture/`, `docs/harness/parity.md`.
