---
title: "Review of spec <spec-id>"
status: done
owner: app-reviewer agent
reviewed: <YYYY-MM-DD>
spec: <spec-id>
pull_request: <number>
commit: <the head commit reviewed, full sha>
lenses: <senior-engineer, security, qa, and each lens the change touches>
verdict: pass | fail
---

# Review of spec <spec-id>

Written by `.claude/agents/app-reviewer.md`. The newest round is on top; earlier rounds stay below it.

## Round <n> (<date>)
### Already exists?
<each new capability: searched where (this app, crm-v2 through the bundle), found nothing | found a second copy at …>
### Findings
1. [blocker|major|minor] <lens> — <file:line> — <problem> — <fix> — <verified|unverified> [— late]
### Files read
<every file read in this round, with its blob id from `git ls-files -s` or `git hash-object`: `<path> <id>`>
### Earlier findings re-checked
- <n>: fixed | not fixed (why)
### Verdict
pass | fail, one line why.
