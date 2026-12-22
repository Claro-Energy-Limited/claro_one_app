---
title: "The Flutter team's agent rules, copied in"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# The Flutter team's agent rules, copied in

These are the official rules the Flutter team publishes for coding agents, copied unchanged so every agent in this
repo reads the same text (crm-v2 spec 20261222-1645 §5.3 item 8).

- **Source:** [flutter/agent-plugins, `rules/`](https://github.com/flutter/agent-plugins/tree/main/rules), at commit
  `9b8106dbf09fcc1d0bda0010acc67914e6dab5e5` (2 Sep 2026). On 22 Dec 2026 that folder held one rule,
  `flutter-hot-reload`.
- **Licence:** BSD-3-Clause, Copyright 2026 The Flutter Authors; the full text is in [LICENSE](LICENSE).
- **Where each copy is read:** Claude Code imports [flutter-hot-reload.md](flutter-hot-reload.md) from `CLAUDE.md`;
  Cursor reads `.cursor/rules/flutter-hot-reload.mdc`; Copilot reads the pointer in `.github/copilot-instructions.md`.
- **Updating:** copy the new files from the source over these, change the commit above, in its own pull request.
  Never edit the copies: if a rule does not fit this app, say so in `AGENTS.md`, which wins.
