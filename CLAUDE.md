# CLAUDE.md

The rules for this repo are in AGENTS.md, imported here so Claude Code reads them every session:

@AGENTS.md

The Flutter team's agent rules (copied in with their source, docs/harness/flutter-rules/README.md):

@docs/harness/flutter-rules/flutter-hot-reload.md

## Claude-only notes
- **Tools.** `.mcp.json` gives you the Dart and Flutter MCP server and Context7. Use the MCP server to run the
  analyzer and the tests before you say "done"; use Context7 for any library's API, never memory.
- **The Flutter plugin.** The Flutter team's Claude Code plugin ("Dart and Flutter", Claude Marketplace) adds their
  skills (widget tests, responsive layout, localization). You may install it for yourself; where a skill and
  AGENTS.md differ, AGENTS.md wins.
- **Review.** `.claude/agents/app-reviewer.md` reviews a pull request and writes `docs/reviews/<spec-id>.md`. The
  owner runs it before approving; you may run it on your own branch first.
- **Commits and pushes** are the person's decision: ask before each one. Never push to `main`, never force-push, never
  use `--no-verify`.
- **Hooks.** Claude hooks that guard edits (locked documents, `bundle/`, the rules files) arrive after crm-v2's task
  A1a. Until then, the rules above and the owner's review hold.
