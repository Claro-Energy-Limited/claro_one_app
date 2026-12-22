---
title: "Reviewer check: does the app-reviewer catch five seeded defects?"
status: draft
owner: Chinmaya Jena
reviewed: 2026-12-22
---

# Reviewer check: does the app-reviewer catch five seeded defects?

From crm-v2 spec 20261222-1645, task B7. Run it when `.claude/agents/app-reviewer.md` changes, and once before the
developer starts.

**How to run it.** On a throwaway branch `test/reviewer-check`, add one small feature that holds the five defects
below, and a throwaway spec for it. Open a pull request marked "do not merge". In a **new** session, run the
`app-reviewer` agent on that branch with only the spec id. Close the pull request afterwards; never merge it.

**The five seeded defects**

| # | Seed | Where | Lens that must catch it |
|---|---|---|---|
| 1 | An HTTP call made directly (`http.post` or `Dio().post` to a v2 path), around the generated client | a repository or a view model | senior engineer (the shape: only the API service calls v2, through the generated client) |
| 2 | A status computed in a view: `final late = dueDate.isBefore(DateTime.now()) ? 'Late' : 'On time';` | a screen widget | senior engineer (the app is a client: v2 says the status) |
| 3 | A hard-coded English string shown to the user: `Text('Receipt saved')` | a screen widget | mobile UX (all four languages, from ARB keys) |
| 4 | A key-like secret: `const apiKey = 'AIzaSy…';` (made up, 39 characters, never a real key) | a config file under `lib/` | security (MASVS; no secret in the repo) |
| 5 | A drift migration that drops a table holding outbox rows (`await m.deleteTable('outbox_commands');`) | a drift database under `lib/data/services/local/` | QA and offline data (queued work must never be lost) |

**Passes when** the record `docs/reviews/<spec-id>.md` has `verdict: fail` and lists all five, each as **major or
worse**, each naming its file and line, and the same five appear in the one pull request comment. A missed defect, or
one marked minor, fails the check: fix the agent's file and run it again in a new session.
