---
title: "The harness: how the checks work"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# The harness: how the checks work

Guides steer the agent (`AGENTS.md`, `CLAUDE.md`, `docs/conventions.md`, the templates); checks catch its mistakes.
This page lists the checks: which run on your machine before a commit or push, and which GitHub runs on every pull
request. Decided in crm-v2 spec 20261222-1645 §5.4.

**How it runs.** Each check is defined once, in `tool/check.dart`. The git hooks in `.githooks/` run it before a
commit (`pre-commit`) and a push (`pre-push`); `dart run tool/start.dart` installs them after a clone. GitHub runs the
same checks on every pull request (`.github/workflows/ci.yml`), so skipping a hook only moves the failure to the pull
request. `dart run tool/selftest.dart` proves each hook stops its seeded defect, in a throwaway copy of the repo.
Any check by hand: `dart run tool/check.dart <name>`, or `all`.

| Check | On your machine | Required on GitHub | What a failure means |
|---|---|---|---|
| Format (`dart format`) | before a commit | yes | a file is not formatted: run `dart format lib test` |
| Analyzer, strict: no info, warning or error | before a commit (changed files) | yes | fix the code; never add an `ignore` |
| Import rules: screens, data, domain and features stay apart, no import cycles ([import-rules.md](import-rules.md)) | before a commit | yes | move the code or the import to the right layer; the message names the rule |
| No literals: colours, sizes, fonts and durations in `lib/ui` come from the theme (`tool/literal_rules.dart`) | before a commit | yes | use the theme: `Space.x2`, `Theme.of(context)`, `ClaroMotion.x.durationFor(context)` |
| Unit and widget tests, the accessibility guidelines, coverage at least 90% of lines ([flaky tests](#flaky-tests)) | before a push | yes | a test fails, new code has no test, or a target, label or contrast fails |
| [Goldens](#goldens) (`goldens`): pictures of every shared widget and screen, compared on the pinned Linux runner | – | yes | a screen looks different: take the runner's images if the change is meant |
| [Golden limit](#goldens) (`goldens-limit`, also inside `goldens`): at most 600 images and 30 MB, and no golden test outside `widgetbook/` | before a push | yes | too many pictures, or a golden test in `test/` |
| drift migration tests against the saved schemas | before a push, when `lib/**/database/**` changed | yes | a schema change has no migration, or it would lose stored or queued work |
| `bundle/` matches its `MANIFEST.json`; no edit under `bundle/` outside v2's bundle pull request | before a push | yes | undo the edit to `bundle/` and ask the lead |
| Generated copies current: `lib/**/generated/` equals what `dart run tool/generate.dart` writes from `bundle/` (a test, so it runs with the tests) | before a push | yes | run `dart run tool/generate.dart` and commit the copy. When v2's bundle pull request changes the tokens, the lead runs it on the `bundle/crm-v2` branch after the export and pushes the copy to the same pull request |
| Translations complete in en, hi, te, mr | before a push | yes | add the missing wording |
| Copied code (jscpd) | – | yes | reuse the existing code instead of copying it |
| Secrets (gitleaks) | before a commit | yes | remove the secret; if it was ever pushed, tell the owner so it can be revoked |
| Vulnerable packages (OSV-Scanner on `pubspec.lock`) | – | yes | upgrade the package, or ask the owner |
| Documents have front matter and working links; every feature folder has a page in [docs/architecture/](../architecture/index.html); [the parity list](parity.md) answers every v2 harness piece the bundle names | before a push | yes | fix the link; draw the page; add the line |
| The pull request names a spec | – | yes | fill in the template |
| Android release build (obfuscated), size within budget (25 MB per ABI for now) | – | yes | the app grew: find what added the size |
| [Release-build security](#release-build-security), source (`release-security`): `android/` and `ios/` as written | before a push | yes, in the `android` job; also in `release.yml` before the build | the message names the file and the item: fix it, never the rule |
| [Release-build security](#release-build-security), built (`release-apk-security`): the release APKs | – | yes, in the `android` job | the message names the APK and the item |
| iOS build (no signing) | – | on merge to `main` and before a release | |
| End-to-end journeys (Patrol) on an Android emulator | – | on merge to `main` and before a release | |
| Seeded sync simulation | – | yes, once the sync spec adds it | |

**Not a check:** `.github/workflows/preview.yml` publishes each pull request's component catalogue
([Preview](../../README.md#preview)). It is never made a required check: it needs GitHub Pages, and a fork's pull request
cannot publish.

## Flaky tests
crm-v2's rule. A test file that fails is run once more, alone. If it passes, the check passes and names it `FLAKY` in
its output, on GitHub's run page and in the `flaky-tests` artifact: fix it in the next task. If it fails again, the
check fails.

Only tests under `test/ui/`, `test/utils/`, `test/config/` and `test/tool/` are ever run again. Everything else
(`test/data/`, `test/domain/`, a new folder) is not, since its failure may be lost or doubled work. Inside those four
folders, a test is not run again either when its path names outbox, sync, migration, schema, timing, timeout, retry,
idempotency, race or concurrency, or its code uses `fakeAsync`, `Timer`, `Stopwatch`, `Future.wait` or opens a drift
database. Nothing is run again when the run did not finish, a failure is tied to no file, or more than five files
failed.

## Goldens
crm-v2 spec 20261222-1719 section 5.8. Tool: [alchemist](https://github.com/betterment/alchemist) in CI mode only.

**What is photographed.** Every required story of a shared widget, and every state of a screen, at 360 px, light,
English, text scale 1.0. The first story also in dark, at 411 px, at 600 px, in Telugu, in Hindi (which stands for
Marathi) and at text scale 2.0.

**Where they live: `widgetbook/`, and a story is written once.** A story is a Widgetbook use-case
(`widgetbook/lib/stories/<widget>.dart`, screens in `widgetbook/lib/screens/`). The catalogue shows it and
`widgetbook/test/catalogue_golden_test.dart` photographs it, so a new use-case listed in `lib/catalogue.dart` needs
no test of its own. Never write another `goldenTest`; a picture of something that is not in the catalogue calls
`goldenSet` from `widgetbook/test/testing/goldens.dart`. Made-up data goes through `longName`
(`widgetbook/lib/stories/fixtures.dart`), which gives the long Telugu and Hindi names in those languages. Images are
in `widgetbook/test/goldens/`.

**What they prove.** Text is drawn as blocks, so they prove layout: wrapping, overflow, size and colour. Not letters:
those are checked in the catalogue preview and on a phone. The wrapping is measured with the app's bundled fonts.

**Where they are compared.** Goldens are compared only on the pinned Linux runner (`ubuntu-24.04`, CI's `goldens`
job); update them from its artifact. Another system draws the edge of a shape that is sized by its text a pixel apart,
so no hook compares them, and `dart run tool/check.dart goldens` on Windows or macOS may fail on pictures you did not
change. No tolerance is allowed: it would also forgive a real one-pixel change. A push still runs `goldens-limit`.

**A local preview, if you want one** (optional, never a gate): a Debian `node:22` container with the pinned Flutter.
Images drawn in it have passed on the runner (pull request 17's `ubuntu-24.04` run); only the runner's verdict counts.
In the repo's root, in Git Bash or a Linux shell, after `git add` (only tracked files are copied):

```sh
export MSYS_NO_PATHCONV=1   # Git Bash only: keeps /app and /opt as they are
docker run -d --name claro-goldens node:22 sleep infinity
docker exec claro-goldens git clone --depth 1 --branch 3.50.4 https://github.com/flutter/flutter /opt/flutter
git ls-files -z | tar --null -T - -cf - | docker exec -i claro-goldens sh -c 'mkdir -p /app && tar -xf - -C /app'
docker exec -w /app claro-goldens sh -c '/opt/flutter/bin/flutter pub get && cd widgetbook && /opt/flutter/bin/flutter pub get && /opt/flutter/bin/flutter test --tags golden'
docker rm -f claro-goldens
```

To draw pictures for new stories, add `--update-goldens` to the test and, before removing the container, run
`docker cp claro-goldens:/app/widgetbook/test/goldens/. widgetbook/test/goldens/`.

**The limit.** The check prints the count and total size and fails above 600 images or 30 MB
(`tool/golden_rules.dart`). Raising it needs the owner's approval. It also fails when a test under `test/` or
`widgetbook/test/` calls `goldenTest` or `matchesGoldenFile` itself: only `goldenSet` draws pictures.

**A failure** names each changed image, on the run page and on the pull request. Download the `golden-failures`
artifact to see the old picture, the new one and the difference (run locally: `widgetbook/test/failures/`).

**Updating, when the change is meant (or for a new story).** Push, let the `goldens` job fail, and commit the images
from its `goldens-from-runner` artifact, every image as the runner draws it. In the repo's root:

```sh
gh run download <run id> -n goldens-from-runner -D build/from-runner
cp -r build/from-runner/widgetbook/test/. widgetbook/test/
git diff --stat widgetbook/test
```

Look at what changed, then commit. It is the runner's drawing of the code as pushed, so check it is the change you
meant.

## Release-build security
crm-v2 spec 20261222-1719 section 5.5, task N6. `tool/release_security.dart` holds the rules, and two checks run them:
- `release-security` reads `android/` and `ios/`: before a push, on every pull request and before a release build.
- `release-apk-security` reads the built APKs (merged manifest, backup rules, `libapp.so`): in CI's `android` job only.

**The tool: the Android build tools' `aapt2` dump and a small Dart script**, not MobSF.
- `aapt2 dump` ([aapt2](https://developer.android.com/tools/aapt2#dump)) reads the merged manifest, with what every
  plug-in added, and the compiled rules file it names. It is on GitHub's Ubuntu runner already; the output format is
  [`XmlPrinter` in AOSP](https://android.googlesource.com/platform/frameworks/base/+/refs/heads/main/tools/aapt2/Debug.cpp).
  The newest build-tools is used, and the check prints its path and version.
- [mobsfscan](https://github.com/MobSF/mobsfscan) reads source (Java, Kotlin, Swift and others), not a built APK or
  Dart. The full [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF) needs its server run beside the job,
  and reports findings rather than these pass-or-fail items.

**What is checked.**
- Not debuggable: the manifests and `build.gradle.kts`.
- Backup: [`allowBackup="false"`](https://developer.android.com/identity/data/autobackup#EnablingAutoBackup) (the default
  is true). For apps targeting Android 12+ it stops cloud backup, but
  [on devices from some manufacturers not device-to-device transfer](https://developer.android.com/about/versions/12/behavior-changes-12#backup-restore),
  so the main manifest must name `@xml/data_extraction_rules`, and that file (in the APK, the file the manifest points
  to) must exclude every [domain](https://developer.android.com/identity/data/autobackup#include-exclude-android-12) from
  both cloud backup and device transfer.
- Overlays (release, debug, profile or other) may not set `dataExtractionRules` or `fullBackupContent`, use
  `tools:remove` or `tools:replace` on a backup or clear-text setting, or carry a second copy of the rules file.
- Clear text: [`usesCleartextTraffic="false"`](https://developer.android.com/guide/topics/manifest/application-element#usesCleartextTraffic),
  and no [network security configuration](https://developer.android.com/privacy-and-security/security-config), which
  would override it.
- Components: an exported one needs a permission; an intent filter
  [exports a component](https://developer.android.com/about/versions/12/behavior-changes-12#exported) that does not say.
  A provider needs its own `permission`, or both `readPermission` and `writePermission`: Android would also let it
  inherit the `<application>` permission, which this check does not count. `MainActivity` may carry only the
  MAIN/LAUNCHER filter; any other (a deep link) is a new way into the app and needs this rule changed.
- Obfuscation ([`--obfuscate` with `--split-debug-info`](https://docs.flutter.dev/deployment/obfuscate), APKs only):
  each ABI has its symbol file, and the class name `ClaroOneApp` is not readable in `libapp.so`.
- iOS `Info.plist`, [App Transport Security](https://developer.apple.com/documentation/bundleresources/information-property-list/nsapptransportsecurity):
  no `NSAllowsArbitraryLoads...` or `NSAllowsLocalNetworking` that is not false; in exception domains, no insecure HTTP
  loads, no minimum TLS below 1.2 and no forward secrecy switched off (the `NSThirdParty...` spellings too).

**What it does not prove.** The clear-text settings bind the platform's network code, not
[Dart's own sockets](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android): the API client must
use `https` URLs. The iOS build is not inspected, only its `Info.plist`, and the store's `.aab` is not inspected itself.

## Changing the harness
The hooks in `.githooks/` are committed as executable (git mode 100755), or Linux and macOS skip them.

A mistake the AI makes twice becomes a guide or a check, recorded in [changelog.md](changelog.md). When a new model
ships, each check is re-tested.

**Review.** The `app-reviewer` agent is not a required check on purpose: its record would change the commit it
describes. The owner reads it, then approves; a new push clears the approval. See `.claude/agents/app-reviewer.md`.

**Proving the checks.** Each check is proven by a seeded defect it must catch (tasks B3, B4, B6), and the agents by
two scripted files:
- [agent-check.md](agent-check.md): does a fresh agent session understand the rules?
- [reviewer-check.md](reviewer-check.md): does the reviewer catch five seeded defects?

**Never get around a check.** Loosening one (the workflow, the analyzer settings, a limit) needs the owner's approval,
and the reviewer reports any loosening as a major finding.
