# Claro One

The field app of Claro Energy's CRM v2, for Android and iOS, built with Flutter.

It is a client of Claro CRM v2 only: every change the app makes is a v2 command, and everything it shows comes from v2.

- **Rules for people and AI agents:** [AGENTS.md](AGENTS.md)
- **Where each file goes, and naming:** [docs/conventions.md](docs/conventions.md)
- **Decided in:** crm-v2 ADR 20261222-1640 and spec 20261222-1645 (the app's harness and the contract bundle)

**Status:** setting up. The Flutter project, the checks and the contract bundle from v2 come next.

**How changes land:** every change is a pull request to `main`. It needs every required check green and the owner's
approval. Nobody pushes to `main` directly.
