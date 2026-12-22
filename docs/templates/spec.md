---
title: "Spec <YYYYMMDD-HHMM>: <what the field user can now do>"
status: draft
owner: <name>
reviewed: YYYY-MM-DD
---

# Spec <YYYYMMDD-HHMM>: <what the field user can now do, in their words>

Feature folder: `lib/ui/<feature>/`. Status moves draft → in-review → approved → done.
Adapted from crm-v2's spec template (`docs/templates/spec.md` there) for the app.

## 1. Who it is for
Who (installer, crew lead, QC engineer ...), where (in the field, on a low-end Android phone, offline or on a weak
signal, in the sun), what they are trying to get done, and the least they need to see and do.

## 1b. The flow, walked
The approved mock-up: a link to `docs/research/prototypes/<YYYYMMDD>-<slug>.html`, and the date and words of the
owner's approval. It is the contract for the screens; any difference here is listed and approved by the owner.

## 2. Problem and goal
What is missing today, and how we will know it works (a measure).

## 3. Non-goals

## 4. Prior art and reuse
How leading field apps solve this (sources). What this app, crm-v2 (through the bundle) or a package already gives,
and what this reuses. Search before writing: a second copy is refused in review.

## 4b. Impact on what exists
- **Touches:** screens, view models, repositories, services, drift tables, ARB keys, shared widgets.
- **Depends on it:** who uses those; each keeps working unchanged or is listed in the design.
- **Could break:** queued work in the outbox, stored data (a drift migration), older app versions still in the field.
- **Tests that protect today's behaviour,** and that must still pass unchanged.

## 5. Design
- **Screens:** ASCII first, phone width (under 600 logical px), built from `lib/ui/core/widgets/`.
- **Every state:** loading, empty, error, offline, no permission; what each shows.
- **v2 commands and queries** used, by their v2 names, from the bundle's API description. The app adds none of its own.
- **Offline:** what is stored on the phone, what waits in the outbox, the idempotency key, what the user sees while
  it waits and when v2 refuses it.
- **Words:** the new ARB keys, in en, hi, te and mr.
- **Permissions on the phone** (camera, location): when asked, and what happens if refused.

## 6. Edge cases and failure
Offline for days, duplicates, retries, v2 refusing a command, a full outbox, an app update with work still queued,
a permission refused, a low-memory phone.

## 7. Non-functional
Start time, frame time, size, battery, personal data (none in logs), languages.

## 8. Tasks
| # | Task | Acceptance criteria | Tests |
|---|---|---|---|

## 9. Rollout
Behind a v2 setting if it changes what crews do; the release track (internal, pilot crew, staged); how to turn it off.

## 10. Open questions
