# AGENTS.md: rules for any AI agent working in this repo

Read this first, every session. It applies to Claude Code, Cursor, Copilot, Codex, Gemini and any other agent, and to
people. Each rule says why. Decided in crm-v2's ADR 20261222-1640 and spec 20261222-1645 (with its amendments).
A change to this file needs the owner's approval.

## 0. What is in place today, and what holds until the rest lands
| Piece | State | Until it lands |
|---|---|---|
| Strict analyzer, format, tests | in place (`analysis_options.yaml`, `test/`) | run them yourself before saying "done" (section 9) |
| GitHub rules on `main` | in place: pull request, the owner's approval, no direct push | |
| The CI gate (`.github/workflows/ci.yml`) | in place (task B4): every check runs on every pull request, and each is a required check on `main` | |
| Local git hooks and one start command (`tool/`) | in place (task B3): after cloning, run `dart run tool/start.dart` once; it installs the hooks | |
| The bundle from crm-v2 (`bundle/`) | arrives through crm-v2's task A2 | do not write an API call, a v2 word or a colour by hand: ask the lead first |
| Claude hooks (guards on edits and commands) | after crm-v2's task A1a | these rules, the review and the owner's approval hold |

## 1. Who uses the app, and where
Installers, crews, field staff, QC and O&M engineers. They work on **low-end Android phones**, **often offline**, in
the sun, sometimes in gloves, and read **Telugu, Hindi or Marathi first**. So: few screens, big targets, short words,
their words, and nothing that needs a signal to work.
*Why:* a screen built for a laptop user fails in a field (crm-v2 R1, R24).

## 2. The app is a client of Claro CRM v2, nothing more
- Every change the app makes is a **v2 command**, sent with an **idempotency key**, through the generated client.
- Every **status, count, rule and permission comes from v2**. Never compute one on the phone; show what v2 says.
- **`bundle/` comes from crm-v2 only** (the API description, v2's words, the design tokens). Never edit it, never
  add a second copy of what it holds. If you need something from v2, ask the lead.

*Why:* one kernel, many callers. A rule written twice drifts, and a phone that decides alone disagrees with the office
(ADR 1640 Decision 2; crm-v2 R3, R5, R11).

## 3. The shape of the code
- **View, view model, repository, service**, the Flutter team's architecture. Folders by feature. Exact places and
  names: [docs/conventions.md](docs/conventions.md).
- **Riverpod** for state and for handing each class what it needs. **go_router** for navigation. **drift** for local
  data, with a migration test for every schema change.
- **A view never calls the API or a service.** A view model never imports drift or the HTTP client. A repository
  never imports another repository.

*Why:* each layer can be tested alone, and the offline outbox has one home.

## 4. Never build a second copy
Before you write a widget, helper, model or provider, **search this repo** (and ask whether v2 already gives it). If it
exists, use or extend it. The copy check (jscpd) fails copied code; the reviewer treats the same logic written
differently as a major finding.
*Why:* two copies drift, and every fix then has to be made twice.

## 5. The process: before code
1. **A mock-up first.** A new screen or flow starts as one clickable HTML file in `docs/research/prototypes/`, with
   made-up data. The owner clicks it through and approves it.
2. **Then a spec** in `docs/specs/<YYYYMMDD-HHMM>-<slug>.md`, from [the template](docs/templates/spec.md), naming the
   user and linking the mock-up. A lasting choice gets an ADR in `docs/adr/` ([template](docs/templates/adr.md)).
3. **Then tests first, then code.**
4. **One task per pull request.** The branch, commit and pull request name the spec
   ([conventions §4.5](docs/conventions.md)); fill in [the pull request template](.github/pull_request_template.md).
5. **The review.** The `app-reviewer` agent (`.claude/agents/app-reviewer.md`) writes `docs/reviews/<spec-id>.md`.
   Only the owner's approval merges; a new push clears it.

*Why:* the owner agrees what the field user sees before anyone builds it (crm-v2 ADR 20261218-1248).

## 6. What every screen must have
- **Every state:** loading, empty, error, offline, no permission. Each one designed, none left to a default.
- **Tap targets of 48 logical px** on every target, on both platforms. *Origin:* crm-v2's `crm-v2-ui` sets 44 px as
  the web's floor; for the app, crm-v2 spec 20261222-1719 (amendment 2) raises it to 48, which passes Android's 48 dp
  and iOS's 44 pt checks.
- **All four languages** (en, hi, te, mr), from ARB keys, never a string in code. Long Telugu words must fit.
- **Light and dark.** Colours, sizes and fonts come only from the theme, which is built from the bundle's tokens.
- **Golden tests:** each state is a Widgetbook use-case; the catalogue's golden test photographs it.
- Flutter's **accessibility guideline checks** (tap target, labels, contrast) in the widget tests.

## 7. Security and privacy
- **No secret, key, token, password or personal data** (names, phone numbers, addresses, photos of people) in code,
  tests, logs, crash reports or commits. Test data is made up.
- Follow **OWASP MASVS** for storage, crypto, sign-in, network and privacy: tokens only in secure storage; TLS only;
  nothing personal in logs; ask for a permission only when the user needs it.
- Release builds are **obfuscated**, with their symbols kept by the release workflow.

*Why:* the repo is public, and the app holds farmers' and crews' data (DPDP Act 2023; crm-v2 R16).

## 8. The Flutter team's rules, and the Dart MCP server
- **The Flutter team's agent rules** are copied into [docs/harness/flutter-rules/](docs/harness/flutter-rules/README.md)
  with their source and licence. Today that is one rule: after editing a `.dart` file under `lib/`, hot reload (or
  hot restart) the running app through the MCP server. Where a Flutter rule and this file differ, this file wins.
- **The Dart and Flutter MCP server** (`dart mcp-server`, set up in `.mcp.json`) gives your agent the analyzer, the
  formatter, `dart fix`, the tests, pub search and the running app. **Before you say "done"**, use it (or the
  commands in section 9) to run the analyzer and the tests, and read the result. "It should work" is not done.
- **Library docs come from Context7** (also in `.mcp.json`), never from memory: Flutter, Riverpod, go_router and
  drift change often.

## 9. Running the checks yourself, and what a failure means
| Command | Passes when | If it fails |
|---|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | no file would change | run `dart format lib test` and commit the result |
| `flutter analyze --fatal-infos` | "No issues found!" | fix the code; never add an `ignore`, never loosen `analysis_options.yaml` |
| `flutter test` | every test passes | a test that fails is a finding, not noise: fix the code or the test, and say which |
| `flutter gen-l10n` | `build/untranslated_messages.json` lists no key | add the missing hi, te or mr wording; never leave a key in English only |

The full list of checks, local and on GitHub, is in [docs/harness/README.md](docs/harness/README.md).
**Never get around a check:** no `--no-verify`, no skipped test, no lowered limit. If a check is wrong, say so in
the pull request and let the owner decide.
