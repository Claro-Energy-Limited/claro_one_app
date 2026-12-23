# Claro One

The field app of Claro Energy's CRM v2, for Android and iOS, built with Flutter.

It is a client of Claro CRM v2 only: every change the app makes is a v2 command, and everything it shows comes from v2.

- **Rules for people and AI agents:** [AGENTS.md](AGENTS.md)
- **Where each file goes, and naming:** [docs/conventions.md](docs/conventions.md)
- **See the components:** [Preview](#preview), the catalogue in a browser
- **Decided in:** crm-v2 ADR 20261222-1640 and spec 20261222-1645 (the app's harness and the contract bundle)

**Status:** setting up. The Flutter project, the checks and the contract bundle from v2 come next.

**How changes land:** every change is a pull request to `main`. It needs every required check green and the owner's
approval. Nobody pushes to `main` directly.

## Preview
The component catalogue (`widgetbook/`) runs in a browser, with real fonts and made-up data. Nothing to install.

- **A pull request's catalogue:** open the link in the pull request's "Catalogue preview" comment
  (`https://claro-energy-limited.github.io/claro_one_app/pr-<number>/`). The comment is written once GitHub Pages has
  built that push, and names its commit. If publishing failed, it says so, with a link to the run.
- **`main`'s catalogue:** https://claro-energy-limited.github.io/claro_one_app/
- **Who gets one:** pull requests to `main` from this repo's own branches, Dependabot's among them. A fork's pull
  request has no write token, so none.
- **Removed on close:** within minutes; the Pages cache may keep serving the folder for a few minutes more. A preview
  left behind (GitHub starts no run for a pull request with a merge conflict, or a removal failed) goes at the next
  merge to `main`. To sweep by hand: Actions > `preview` > Run workflow, on `main`.
- **Not a required check:** `preview` never blocks a merge. If it fails, re-run it.
- **Public:** anyone with the link can open a preview, so only made-up data goes into the catalogue.
- **Limits:** a preview is about 37 MB (measured 23 Dec 2026, symbol files removed). A Pages site may hold 1 GB, so
  about 25 open previews fit beside `main`'s. Pages has a soft limit of 10 builds an hour: each push to a pull request
  asks for one, and each merge for two
  ([GitHub Pages limits](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits)).

**Set up once, done 2026-12-23 with the owner's approval:** GitHub Pages is on (Settings > Pages > Deploy from a branch:
`gh-pages`, root). Only the `preview` workflow should write to `gh-pages`.

**`gh-pages` is protected, done 2026-12-23 with the owner's approval:** the ruleset "gh-pages: no deletion or force
push" blocks deleting the branch and force pushes, so its history cannot be rewritten (the `preview` workflow never
force-pushes). Ordinary pushes are not restricted: GitHub does not accept its Actions app as a bypass actor on a
repository ruleset, so restricting updates would stop the `preview` workflow too. Anyone with write access can still add
a commit to `gh-pages`, and every such commit stays in its history.
