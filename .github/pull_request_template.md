<!-- Title: the main commit's subject, e.g. "feat(material_receipt): record a receipt offline (spec 20270105-1030)" -->

## Spec
`docs/specs/<spec-id>-<slug>.md` <!-- Every pull request names one spec. One task per pull request. -->

## Who it is for
<!-- The field user, where they are, and what they can now do (from the spec's section 1). -->

## What changed
<!-- In plain words: what the user sees, then what the code does. Name any shared widget added or changed. -->

## Screens checked
<!-- For each screen: the states (loading, empty, error, offline, no permission), light and dark, the four languages,
     the phone it was run on. Golden images changed: list them and say why. Write "none" if no screen changed. -->

## Tests
<!-- The tests added or changed, and what each proves from the user's side (offline, duplicate, retry cases). -->

## Checks
- [ ] `dart format --output=none --set-exit-if-changed lib test` passes
- [ ] `flutter analyze --fatal-infos` says "No issues found!"
- [ ] `flutter test` passes
- [ ] No secret, key or personal data; test data is made up
- [ ] Nothing under `bundle/` or `generated/` edited by hand; no rule loosened (CI, analyzer, limits)
- [ ] The `app-reviewer` record is at `docs/reviews/<spec-id>.md` (or the owner will run it)
