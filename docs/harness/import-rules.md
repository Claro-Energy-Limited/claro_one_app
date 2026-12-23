---
title: "The import rules check"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# The import rules check

Keeps the app's layers apart (crm-v2 spec 20261222-1719 section 5.5, task N4). Run it by hand with
`dart run tool/check.dart imports`; it also runs before every commit and as the `imports` job on every pull request.

## The rules

They live in [tool/import_rules.yaml](../../tool/import_rules.yaml), each with an id that the failure message names.

| Rule id | What it forbids |
|---|---|
| `ui-no-services` | `lib/ui/**` importing `lib/data/services/**`, or a network or storage package: `dio`, `http`, `drift*`, `sqlite3*`, `sqflite*`, `shared_preferences`, `flutter_secure_storage` |
| `data-no-ui` | `lib/data/**` importing `lib/ui/**` |
| `domain-no-data-or-ui` | `lib/domain/**` importing `lib/data/**` or `lib/ui/**` |
| `ui-no-cross-feature` | a feature folder under `lib/ui/` importing another one; only `lib/ui/core` is shared (and `core` may not import a feature) |
| `api-client-only-in-api-service` | anything outside `lib/data/services/api/` importing the generated API client in `lib/data/services/api/generated/` |
| `no-cycles` | two or more files importing each other in a loop, or a file importing itself |

Generated code (l10n, the API client, `*.g.dart`, `*.freezed.dart`) is not checked as an importer; the generated
translations import each other in a loop by design.

A `forbid` rule whose `from` folder holds no file fails the check (`rule ui-no-services matches no files: was a folder
renamed? ...`), so renaming a folder cannot switch a rule off quietly. A layer that is not built yet (`lib/data/`,
`lib/domain/` today) is declared `optional: true` in the yaml; remove that line when the layer exists.

A failure reads, for example:
`lib/ui/start/start_screen.dart:5 imports lib/data/services/api/x.dart: screens may not call services, the network or storage packages; go through a repository (tool/import_rules.yaml, rule ui-no-services)`.
Fix it by moving the code or the import to the right layer. Never add a rule exception to get past it: loosening a rule
needs the owner's approval.

## What was checked, and why it is a script

The spec asks first whether an existing lint package or analyzer plugin expresses all of these rules (R27). Checked on
2026-12-22 with Context7 and the pub.dev package pages:

| Option | Finding |
|---|---|
| `custom_lint` and the packages built on it (`import_guard_custom_lint`) | `custom_lint`'s README says it is no longer under active development and points to the official analyzer plugin API. Not a base to start on. |
| `import_lint` 2.0.0 (analyzer plugin; rules are `target`, `from`, `except` globs) | Covers the folder rules. Cannot say "a feature may not import a *different* feature" without one rule per feature, so a new feature would go unguarded. Has no cycle check. A rule has an id but no message of our own. |
| `import_guard` 0.2.0 (analyzer plugin; an `import_guard.yaml` per folder with `deny` lists) | Same limits: no cross-feature rule, no cycles, no message of our own. Rules are spread across folders, so one file does not show the whole picture. |
| `layerlens` | Draws dependency diagrams; does not fail anything. |
| Dart's analyzer plugin system itself (`analysis_server_plugin`) | Would mean writing and maintaining a plugin package, and every analyze run (laptop, CI and the IDE) loads it. More than the job needs. |

So no package covers all six rules, and none says "move this to a repository" in our words. A script does, in about
380 lines: `tool/import_rules.dart` reads the rules, reads every `import`, `export` and `part` (including
`if (dart.library...)` imports, skipping comments), turns relative and `package:claroone/...` forms into one `lib/`
path, applies each rule, and finds cycles (Tarjan's algorithm). The only dependency it adds is `yaml`, from the Dart
team, as a dev dependency. If an official plugin later covers all six rules, the script can be retired.

## Proof

- Unit tests, one seeded import per rule and a cycle, and `main` passing: `test/tool/import_rules_test.dart`.
- The hooks' self-test (`dart run tool/selftest.dart imports`) seeds each rule's defect into a throwaway copy of the
  repo and expects the commit to be refused with that rule's id.

## Adding a layer or a feature

A new feature folder under `lib/ui/` needs no change. A new layer, or a new place for the generated client, is a change
to `tool/import_rules.yaml` and needs the owner's approval.
