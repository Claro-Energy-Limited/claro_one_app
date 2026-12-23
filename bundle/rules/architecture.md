### R1. Think about the person first (from the global CLAUDE.md)
Name the user (internal team / consumer / partner / field crew), where they are (phone in the
field, laptop at a desk, offline?) and the least they need. Use their words, never table names.
Every spec opens with this. Operators get phone-first screens; admins get laptop screens.

### R3. Every change is a command; every command is the same shape
A command has: a name in the business's words, a Zod input schema, an **actor** (user, agent,
system, partner), an **idempotency key**, a declared **side-effect class**
(`read | reversible | irreversible | money | stock`), the policy check, the state change, and
the events it emits. Commands are the ONLY way state changes — screens, the mobile app, agents,
imports, scripts and backfills all call commands. A one-off data fix is a command too (so it is
checked, logged and replayable), never a raw `UPDATE` in a pod.

### R5. One policy engine; access is data, never `role === 'X'`
`can(actor, action, resource)` and `scopeFilter(actor, resourceType) → SQL predicate` are the
ONLY answers to "may they" and "what may they see". They live in the kernel. Every command, list,
count, export, notification audience and agent read calls them. The model is a versioned DSL
file with table-driven tests per role and per agent in CI, and nobody can grant more than they
hold. Model access as relationships (Zanzibar-style: user → member of firm → assigned to
project → place → site) plus attributes (service line, state). Roles are bundles of grants,
each held through an access entry with its own reach (one entry must both grant and reach);
per-user overrides and profiles are data. A role-name check is only for who a person IS
(which review lane), never for access. Postgres Row-Level Security on project columns is
the safety net under the engine, not a replacement for it. Unknown = denied (fail closed).

### R8. Meaning comes from types, never names
A step is "installation" because its metadata says `milestone_type = installation`, not
because it is called "Panel Mounting". A task is a material receipt because of its field type,
not its title. No code anywhere may match on a display name or label.

### R11. One definition per number
Every count, rate, status and reason ("installed", "stuck because", "% received") is defined
ONCE, in the module that owns it, as a projection built from events, and every screen, export,
report, rule and agent reads that projection. If two screens compute the same number, one is
wrong. House/site status ("where, why, who, since, late") is a first-class projection.

### R13. The API is a product
One versioned public API (`/v1`), generated from the same command/query schemas, with
idempotency keys on every write, cursor pagination, a stable error taxonomy (`CODE`,
human message, field), and request IDs. The web app uses the same API. Webhooks are delivered
from events with a delivery log and retries.

### R15. Offline-first field app on a sync protocol
The mobile app syncs a scoped slice through a delta-sync protocol keyed on the event log
(cursor per device), sends commands with idempotency keys from an outbox, and gets explicit
conflict results. The server never deletes on the phone what it merely forgot to return.

### R16. Files, PII and the law
Files are object-storage URIs uploaded directly by presigned URL with an `is_uploaded`
handshake. The API hands out short-lived signed URLs (cached, renewed by the client), never
paths. One media service serves every module: hash, EXIF/GPS/time, derivatives, AI checks as
async evidence. Every PII column (phones, names, locations, photos, Aadhaar-like ids, bank
details) is tagged in the schema. The tags drive masking in logs, exports and agent context,
plus retention jobs and **DPDP Act 2023 / Rules 2025** access and erasure. National ids and
bank details are tokenised or encrypted. There is a breach runbook. Target OWASP ASVS L2. Money
and stock changes go to an append-only, hash-chained audit.

### R18. Observability, SLOs and delivery from day one
OpenTelemetry traces across HTTP, commands, events, jobs and agent runs, with `actor`,
`project` and `command` on every span, and trace ids in every JSON log line. Three to five
user-journey SLOs (task submit, sync upload, list p95, dispatch create, relay lag) with burn-rate
alerts, and the error budget decides fix vs feature. Health checks are cheap, separate and exempt
from rate limits.
- **Trunk-based development** with feature toggles kept as an inventory (owner, expiry, and a
  test that fails after expiry; every risky gate or integration has an ops kill switch). No
  long-lived environment branches.
- DORA metrics tracked automatically. AI-written code raises change volume, so watch change-fail
  and rework rates.
- Staging has the prod shape (≥2 replicas, same IaC, masked prod data).

### R19. Tests that prove the rules
Mostly integration tests, on real Postgres (testcontainers, an isolated schema per file),
using **test-data builders per aggregate**, so fixtures never collide. Per command: a policy
test (who may / may not), an idempotency test, the event emitted, the projection updated. Per
module: the boundary lint plus tests run in isolation. **Property and invariant tests** for the
hard rules: the ledger reconciles, one active dispatch per USC, the policy model, no transition
strands state. A **seeded simulation** of the field sync (offline, duplicates, reordering).
Contract tests only at CRM ↔ Pulse and app ↔ API. Per agent and tool: evals (agentic.md A8).
Test from the user's side: a test that agrees with a seeded bug proves nothing.

### R20. Process: idea → spec → ADR → build, one source of truth
No code without a spec (`docs/specs/<timestamp>-<slug>.md`). Every lasting design choice is an
ADR (`docs/adr/`, Nygard format, superseded never edited). Anything with real trade-offs gets a
design doc with **alternatives considered** and **non-goals**. Before designing, read how the
leading companies built the same thing (`sources.md`), and never assume. Status lives in a
generated index, never in hand-written prose that grows.
**The architecture is drawn, not written (user, 2026-12-01).** There are three kinds of visual HTML
page under `docs/architecture/`, all linked together:
- the whole system (`index.html`);
- one page per module (`modules/<module>.html`);
- one page per business flow (`flows/<flow>.html`).

Each page is mostly diagrams (map, ERD, statechart, command → event, links in and out, screens),
with only a line or two of words per diagram. Each page shows as-built and target. Every change
that adds or changes a module, flow, event, table or decision updates its page **in the same
change**, every time. The markdown docs stay the detailed record for the AI; the HTML is what
people read. How to build the pages: `references/architecture-pages.md`. The docs check fails
when a module or flow has no page, or a page link is broken.
Design is shown as ASCII in chat first. Spec IDs are timestamps/slugs, so branches never
collide on a number. The spec is updated before code diverges from it. Agree the WHOLE flow of
a module with its users before building it — not one UAT round at a time.

### R22. One fact, one home, one writer
Before adding a column, find where that fact already lives. A fact (a device IMEI, a site's
district, an engineer's area) is stored once, written by one command, and read everywhere
else through its owner's query or projection. Never copy it "for convenience".

### R24. The field's language, time, money and place
Field and farmer screens ship in Hindi, Telugu and Marathi from day one (message catalogues per
domain, with a CI key-parity check). Operators get phones with 44 px targets; admins get
laptops. Time is `timestamptz` in UTC, with IST as the domain calendar for "today", due dates and
reports. Money is integer paise plus a currency, computed only from the ledger, never on a
client. Location is PostGIS. Places are reference data matched by normalised key + aliases and
merged by a person, never `findOrCreate`d from a sheet.

### R26. One component system, everywhere (full standards: the `crm-v2-ui` skill)
UI is built from one shared package (`packages/ui`, on shadcn/Radix + Tailwind). Its tokens come
from the Claro design language (v1 Spec 303: Claro red = the action and where you are, violet =
AI only, rose for failure, dark by default, Geist, one easing curve). The same tokens are
exported (Style Dictionary) to the Android app. Every component:
- lives in Storybook with all its states, light/dark, long Hindi/Telugu strings and phone width;
- passes accessibility checks;
- has an owner.

Screens are composed from shared screen patterns (page header + filter chips, data table, side
panel, form, empty and error states, proposal card), never from one-off local components. A new
component is added to the system first, then used. No hardcoded colours, spacing or copy (copy
lives in message catalogues). Before designing a screen, look at the matching reference in the
leading products and cite it in the spec. Keep enterprise density: full width, no oversized
cards.

### R27. Reuse, then research, then build
Before creating anything, in this order:
1. Search this repo: `packages/*`, kernel, and other modules' `public/`.
2. Check v1 (`claro-ai-crm`) for proven logic to PORT with its tests. Never copy its shape
   blindly; `modules.md` says what to keep.
3. Look for a proven library or standard (`sources.md`, then fresh research).
4. Build it yourself, last.

Every spec has a **"Prior art and reuse"** section that records what was found, what was reused,
and why anything is built new. A second implementation of something that already exists is a
red flag.
