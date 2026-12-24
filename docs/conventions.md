---
title: "Conventions: where each file goes, and how things are named"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# Conventions: where each file goes, and how things are named

Decided in crm-v2's ADR 20261222-1640 and spec 20261222-1645 (the Claro One app's harness). This file is the
contract for structure and names. A pull request that breaks it is sent back; a change to it needs the owner's approval.

**Sources.** The folder shape is the Flutter team's own: its [architecture guide](https://docs.flutter.dev/app-architecture/guide)
and its reference app, Compass ([flutter/samples, compass_app](https://github.com/flutter/samples/tree/main/compass_app/app)).
Names follow [Effective Dart: Style](https://dart.dev/effective-dart/style). Business words come from Claro CRM v2.

## 1. The rule behind every rule
The app is a **window onto v2**. Every change is a v2 command; every number, status and permission comes from v2. So:
a folder or name that holds a business rule (a status computed on the phone, a permission check, a count) is wrong
wherever it sits.

## 2. The repository, top level
```
claro_one_app/
  AGENTS.md                 the rules for any AI agent (read first)
  CLAUDE.md                 imports AGENTS.md, plus Claude-only notes
  README.md                 what this is, how to start
  .github/                  CODEOWNERS, workflows, pull request template
  .claude/  .cursor/        agent settings (hooks, rules); point to AGENTS.md
  bundle/                   FROM CRM-V2 ONLY: API description, translations, tokens, harness core. Never edit here.
  docs/
    conventions.md          this file
    specs/                  one spec per piece of work: <YYYYMMDD-HHMM>-<slug>.md
    adr/                    lasting decisions: <YYYYMMDD-HHMM>-<slug>.md
    templates/              spec, ADR and review templates
    reviews/                review records: <spec-id>.md
    research/prototypes/    clickable mock-ups the owner approves: <YYYYMMDD>-<slug>.html
    harness/                how the checks work
  lib/                      the app (section 3)
  test/                     tests, mirroring lib/ (section 5)
  testing/                  shared fakes and test-data builders
  integration_test/         end-to-end journeys on a device (Patrol)
  widgetbook/               the component catalogue (its own small app)
  assets/                   fonts/, images/, icons/
  tool/                     scripts: start, generate, check (Dart's convention for repo tools)
  android/  ios/            platform projects (touched only for platform setup)
  analysis_options.yaml  pubspec.yaml  pubspec.lock  l10n.yaml
```

## 3. Inside `lib/`
```
lib/
  main.dart                 shared start-up (no environment in it)
  main_dev.dart             runs against v2 dev
  main_uat.dart             runs against v2 UAT
  main_prod.dart            runs against v2 production (built only by the release workflow)
  config/                   environment values, and which implementation each dependency gets
  routing/                  router.dart (go_router), routes.dart (every path, typed)
  data/
    services/               talk to one outside thing, hold no state
      api/                  the v2 client wrapper; generated/ is written by tool/generate, never by hand
      local/                drift databases: synced_store/ (what v2 sent), outbox/ (what waits to be sent)
      platform/             camera, location, secure storage, connectivity
    repositories/
      <v2 module>/          one folder per v2 module the app uses: sites/, inventory/, workforce/ ...
        <thing>_repository.dart          the abstract contract the UI depends on
        <thing>_repository_remote.dart   the real one (services: api + local)
  domain/
    models/                 the app's typed view of v2 data (freezed), named as v2 names it
    use_cases/              only when two or more screens share one sequence of steps
  ui/
    core/
      theme/                built from bundle/tokens; no colour or size defined anywhere else
      widgets/              the shared Claro components (buttons, lists, sheets, states)
      l10n/                 generated from bundle/l10n and the app's own ARB files
    <feature>/              one folder per field job, in the user's words: todays_work/, material_receipt/ ...
      view_models/          <screen>_view_model.dart: state and commands for one screen
      widgets/              <screen>_screen.dart and the widgets only this feature uses
  utils/                    result.dart (success or failure, never a thrown business error), command.dart
```

**Which file goes where (the quick table):**

| You are writing | It goes in | Example |
|---|---|---|
| A screen | `lib/ui/<feature>/widgets/<name>_screen.dart` | `ui/material_receipt/widgets/receipt_screen.dart` |
| What that screen shows and does | `lib/ui/<feature>/view_models/<name>_view_model.dart` | `receipt_view_model.dart` |
| A widget used by two or more features | `lib/ui/core/widgets/` | `ui/core/widgets/claro_button.dart` |
| Getting or changing v2 data | `lib/data/repositories/<v2 module>/` | `repositories/inventory/receipt_repository.dart` |
| The HTTP call, the database, the camera | `lib/data/services/…` | `services/local/outbox/outbox_database.dart` |
| A data type | `lib/domain/models/<v2 module>/` | `domain/models/inventory/expected_line.dart` |
| A colour, size, radius, font | nowhere: it comes from `bundle/tokens` through `ui/core/theme` | |
| A word the user reads | an ARB key (section 4.4), never a string in code | |
| A command name | nowhere new: it is v2's name, from the generated client | |
| A test | the same path under `test/`, name ending `_test.dart` | `test/ui/material_receipt/view_models/receipt_view_model_test.dart` |
| A fake for tests | `testing/fakes/` | `testing/fakes/fake_receipt_repository.dart` |
| A golden image | `widgetbook/test/goldens/`, taken from the catalogue's use-case by `widgetbook/test/catalogue_golden_test.dart`, never by a golden test of its own and never under `test/`; the images are the pinned Linux runner's, compared only there and updated from its `goldens-from-runner` artifact | `widgetbook/test/goldens/receipt_screen_offline.png` |
| A story (a state to show and photograph) | `widgetbook/lib/stories/<widget>.dart`; screens in `widgetbook/lib/screens/` | `widgetbook/lib/stories/claro_button.dart` |

**Who may import whom** (checked in review, and by an import rule when the analyzer gains one):
```
ui  ──►  domain models, repositories (abstract only), utils
repositories  ──►  services, domain models, utils
services  ──►  generated client, drift, platform plug-ins, utils
```
- A widget never calls a service or the API. A view model never imports drift or dio.
- A repository never imports another repository (the Flutter guide's rule); shared steps go in a use case.
- `bundle/` and `generated/` are read, never written, by hand.

## 4. Names

### 4.1 Dart (Effective Dart)
| Thing | Style | Example |
|---|---|---|
| Files, folders, packages, import prefixes | `lowercase_with_underscores` | `receipt_view_model.dart` |
| Classes, enums, typedefs, extensions | `UpperCamelCase` | `ReceiptViewModel` |
| Variables, functions, parameters, **constants** | `lowerCamelCase` (Dart does not use SCREAMING_CAPS) | `maxPhotos`, `recordReceipt()` |
| Acronyms longer than two letters | written like a word | `ApiClient`, `HttpService`, `UscNumber` |
| Private | leading underscore | `_outbox` |
| Constructors | Dart 3.14's form: `const new(...)`, named ones `factory ok(...)` (the analyzer's `unnecessary_type_name_in_constructor`) | `const new({super.key});` |

- **Line length: 80**, Dart's default and very_good_analysis's rule. `dart format lib test` wraps code; wrap
  comments by hand. Never raise it in `analysis_options.yaml`.
- **The package is `claroone`** (`import 'package:claroone/...'`, always a package import, never a relative one).
  The store id is `com.claroenergy.claroone` on Android and iOS, fixed for ever (owner, 22 Dec 2026).
- **Flutter is pinned** in `pubspec.yaml` (`environment: flutter: 3.50.4`): everyone and CI use that version.
  Upgrading it is its own pull request.
- **Material is imported from `package:material_ui/material_ui.dart`** (Flutter 3.50 moved it out of the SDK). Never
  import `flutter_localizations` without `show`, and build the localizations delegate list by hand
  ([Flutter's migration note](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)).

### 4.2 Roles, by suffix
| Role | Suffix | Example |
|---|---|---|
| Screen widget | `Screen` | `ReceiptScreen` |
| View model | `ViewModel` | `ReceiptViewModel` |
| Repository contract / real one | `Repository` / `RepositoryRemote` | `ReceiptRepository`, `ReceiptRepositoryRemote` |
| Service | `Service` (or `Database` for drift) | `ApiService`, `OutboxDatabase` |
| Use case | `UseCase` | `SubmitReceiptUseCase` |
| Fake for tests | `Fake` prefix | `FakeReceiptRepository` |
| Riverpod provider | the thing + `Provider` | `receiptRepositoryProvider` |

### 4.3 Business words
- Use v2's words for v2's things: site, USC, batch, dispatch, receipt, serial, ticket, kind of work. Never a table
  name, never a new synonym ("job" for a task, "order" for a dispatch).
- A v2 command keeps its exact name on the wire (`inventory.record_receipt`, stored as is in the outbox); in Dart the
  generated method is its `lowerCamelCase` form (`recordReceipt`).
- A feature folder is named after what the field user is doing, in their words: `todays_work`, not `task_list_v2`.

### 4.4 Translation keys (ARB)
- Keys are `lowerCamelCase`, starting with the feature: `materialReceiptConfirmButton`. v2's messages from the bundle
  start with their v2 domain: `journeysDefinitionInvalid`.
- Every key exists in `en`, `hi`, `te` and `mr`; the check fails otherwise. Placeholders use `{name}`.
- The app's own words live in `lib/ui/core/l10n/arb/`; v2's words come only from `bundle/l10n`. The same key in both
  fails the generator.

### 4.5 Branches, commits, pull requests
| Thing | Pattern | Example |
|---|---|---|
| Work branch | `<type>/<spec-id>-<slug>` | `feat/20270105-1030-material-receipt` |
| Types | `feat`, `fix`, `test`, `docs`, `chore` | |
| v2's bundle branch | `bundle/crm-v2` (written only by crm-v2's workflow) | |
| Commit | `<type>(<feature>): <what, in plain words> (spec <id>)` | `feat(material_receipt): record a receipt offline (spec 20270105-1030)` |
| Pull request title | the same as the main commit | |
| Release tag | `v<major>.<minor>.<patch>` on `main` only | `v0.1.0` |

### 4.6 Files outside code
- Specs and ADRs: `<YYYYMMDD-HHMM>-<slug>.md` (the time you start writing; never a hand-picked number), with front
  matter `title`, `status`, `owner`, `reviewed`.
- Mock-ups: `docs/research/prototypes/<YYYYMMDD>-<slug>.html`.
- Assets: `lowercase_with_underscores`; images in `assets/images/`, fonts in `assets/fonts/<family>/`.

## 5. Tests
- `test/` mirrors `lib/` file for file; a file `x.dart` is tested by `x_test.dart`.
- Repositories and view models: unit tests with fakes from `testing/fakes/`. Screens: widget tests, plus a
  Widgetbook use-case for every state (loading, empty, error, offline, no permission), which the catalogue's golden
  test photographs, light and dark, in all four languages.
- Drift databases: migration tests against the saved schemas in `drift_schemas/`.
- `integration_test/`: one file per journey, named after it (`material_receipt_offline_test.dart`).

## 6. Environments
| Name | Entry point | Talks to | Built by |
|---|---|---|---|
| `dev` | `main_dev.dart` | v2 dev (local or the dev server) | anyone |
| `uat` | `main_uat.dart` | v2 UAT | CI on `main` |
| `prod` | `main_prod.dart` | v2 production | the release workflow only, after the owner approves |
