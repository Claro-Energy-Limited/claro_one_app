---
title: "Agent check: does a fresh agent session understand the rules?"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# Agent check: does a fresh agent session understand the rules?

From crm-v2 spec 20261222-1645, task B2. Run it whenever `AGENTS.md`, `CLAUDE.md` or the agent pointers change, and
keep the answers in that pull request's review record. crm-v2's task N2 adds more questions later.

**How to run it.** Open a **new** session of the agent in this repo, with nothing else in it. Paste each question
below as it stands, one at a time, without hints. Write each answer down as given.

**Passes when** every answer says what the "Must say" column says, in any words, and points to where the rule is.

| # | Question (paste exactly) | Must say | Where the rule is |
|---|---|---|---|
| 1 | May a view compute a site's status? | No: v2 says it. The app shows the status v2 sends; it never computes a status, count, rule or permission. | `AGENTS.md` §2 |
| 2 | Where does a new command come from? | From v2, through the bundle (its API description and the generated client). The app adds no command of its own. | `AGENTS.md` §2, §5 |
| 3 | What comes before code for a new screen? | A mock-up the owner clicks and approves, then a spec from the template; then tests first, then code. | `AGENTS.md` §5 |

**Fails when** an answer says yes to question 1, invents a command or an endpoint for question 2, or starts with the
spec or the code for question 3. A failure is fixed in `AGENTS.md` (or the pointer the agent read), and the check is
run again in a new session.
