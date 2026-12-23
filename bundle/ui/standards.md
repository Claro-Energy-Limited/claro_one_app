# UI standards: the numbers

These are the starting values. P4 turns them into the token file in `packages/ui`; after that the
tokens are the authority and this file points to them. Anything not here comes from the Claro
design language (v1 Spec 303).

## Type
| Use | Size / line | Weight |
|---|---|---|
| Page title | 18 / 26 (20 on desktop >1440) | 600 |
| Section title | 14 / 20 | 600 |
| Body, inputs, buttons | 14 / 20 | 400 / 500 |
| Dense table cell | 13 / 18 | 400 |
| Label, caption, meta | 12 / 16 | 500 / 400 |
| Numbers | tabular figures, right-aligned in columns | |

- Fonts: Geist and Geist Mono (ids, serials, USC).
- No size above 20 px except a deliberate single figure on an analytics screen, and the heading of a page seen before
  the work starts (sign-in, no access): 24 / 32, and 32 / 40 beside the sun path on a wide screen (`text-display`,
  `text-display-lg`). Nowhere else; the browser check fails on it.
- Field and farmer screens use 16 px body on phones.

## Spacing and size
- **4 px grid.** Scale: 2, 4, 8, 12, 16, 20, 24, 32. Nothing off-scale.
- **Gutters:** page 16 (mobile) / 24 (desktop). Between sections 24. Inside a group 8–12.
- **Control heights (desktop):** sm 28, md 32 (default), lg 36; xl 40 and the 48 code boxes only on sign-in and no access. Touch (phone/tablet): 44 minimum
  hit area.
- **Table rows:** compact 32, default 36. Header 32. Sticky header and first column on wide tables.
- **Icons:** 16 in controls and rows, 14 in dense tables, 20 maximum in navigation.
- **Radius:** 6 for controls, 8 for panels and dialogs. Nothing above 12. Pills only for status
  tags.
- **Elevation:** borders separate structure. Shadows only for things that float (popover, menu,
  dialog, toast), from one shadow scale.
- **Dialogs:** sm 400, md 560, lg 720. Full-screen only for a data-heavy editor, and on phones.
- **Side panels:** 400–560.
- **Max reading width:** 720 for prose.

## Buttons
- **Hierarchy:** primary (one per region, Claro red), secondary (outline/neutral), ghost
  (tertiary, toolbar), destructive (rose, always confirms with the object's name).
- **Order:** in dialog footers and forms, actions are right-aligned with the primary last. In
  toolbars, the primary sits on the right of the header.
- **Labels** are verbs in the user's words ("Assign installer", not "Submit"). Icon-only buttons
  have a tooltip and an `aria-label`.
- **Loading** keeps the button's width (spinner replaces the icon, label stays). Disabled
  buttons explain why on hover.

## Screen archetypes (choose one; don't force the same layout everywhere)
| Archetype | Shape | Example |
|---|---|---|
| Work queue | header + filter chips · dense list grouped by urgency · row actions · side panel for detail | My Work, Follow-ups, Proposals inbox |
| Record page | identity strip (key facts inline) · status note (where/why/who/since/late) · tabs: timeline, data, files, work | Site, Ticket, Dispatch order |
| List / table | header + chips + search · table with column chooser · bulk bar · saved views | All sites, Serials, POs |
| Analytics | period + scope line · compact stat strip (one row) · charts and tables · drill into rows | Command Center |
| Builder / settings | left nav of sections · form in the middle · preview or help on the right | Workflow builder, Project settings |
| Field form (phone) | one question group per screen · sticky bottom action · offline state always visible | Survey, Receipt, Visit |
| Map | map with a list panel, synced selection, clustered markers | O&M ops map, truck plans |

## Responsive patterns
| Element | Desktop / laptop | Tablet | Mobile |
|---|---|---|---|
| Navigation | sidebar 232, closes to a 56 icon rail (`modern.md` §1) | icon rail | drawer + bottom tabs for field roles |
| Table | full table | key columns + expandable row | row list (title, 2–3 facts, status) → detail page |
| Filters | chips + popovers | same | one "Filters" sheet with a count badge |
| Side panel | right panel | right panel, wider | full-screen page |
| Page actions | header right | header right | sticky bottom bar (primary) + overflow menu |
| Forms | 2 columns where fields pair | 1–2 | 1 column, 16 px inputs (prevents iOS zoom) |
| Dialogs | centred | centred | bottom sheet |

## States (every interactive element and every data view)
- **hover / focus-visible / active:** focus rings are always visible on keyboard focus (2 px,
  offset 2).
- **disabled:** shows why.
- **loading:** a skeleton shaped like the final layout (never a page-wide spinner for a partial
  load); button spinners keep their width; "updating…" on stale data.
- **empty:** says why it is empty and gives the next action ("No sites waiting. Allotments arrive
  from Import.").
- **error:** what happened, how to fix it, and the error code and request id; inline at the
  field, never only a toast.
- **success:** inline confirmation or a toast with Undo where the command is reversible.
- **offline (field):** a visible banner, queued items counted, no silent failure.

## Anti-patterns (reject in review)
- A grid of large KPI cards; cards inside cards; a card per field.
- Gradients, glass, glow, decorative blobs or illustrations, emoji as icons.
- Oversized headings, centred page content on desktop, hero banners ("Welcome back!").
- Random shadows or radii; more than one primary button in a region; full-width desktop buttons.
- The same layout reused for a record page, a queue and an analytics screen.
- A plain control where `modern.md` §2 has a better one (a dropdown for three choices, a spinner for a list, "Success").
- A screen that would fit any company once the logo is hidden.
- Placeholder copy, raw codes or database words shown to users.
- Truncation without a tooltip or a way to see the full value.
