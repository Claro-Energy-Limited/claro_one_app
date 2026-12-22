# AGENTS.md: rules for any AI agent working in this repo

Read this first, every session. It applies to Claude Code, Cursor, Copilot, Codex, Gemini and any other agent.

**Status:** the harness is being set up (crm-v2 spec 20261222-1645). Until the Flutter skeleton and checks land,
do not add app code. The full version of this file arrives with task B2.

## The rules that already hold
1. **Who uses the app:** installers, crews, field staff, QC and O&M engineers, on low-end Android phones, often
   offline, reading Telugu, Hindi or Marathi first. Design for them: few screens, big targets, their words.
2. **The app is a window onto Claro CRM v2.** Every change is a v2 command with an idempotency key; every status,
   count and permission comes from v2. Never compute a business rule on the phone.
3. **`bundle/` comes from crm-v2 only.** Never edit it. If you need something from v2, ask the lead.
4. **Structure and names:** [docs/conventions.md](docs/conventions.md). Follow it exactly.
5. **Process:** a mock-up the owner approves, then a spec in `docs/specs/`, then tests first, then code. One piece of
   work per pull request; the pull request names its spec.
6. **Never build a second copy.** Search the repo first.
7. **No secrets, keys or personal data** in code, tests, logs or commits.
8. **Nothing reaches `main` without a pull request, passing checks and the owner's approval.** Do not try to get
   around it.
