## The twelve standards (details and numbers in `references/standards.md`)

1. **Precise alignment.** Everything sits on the 4 px grid and shares edges. Labels, inputs,
   table headers and cells line up. Numbers are right-aligned with tabular figures.
2. **Buttons.** One size scale (28 / 32 / 36 px on desktop; 40 px controls and 48 px code boxes only on sign-in and no access;
   44 px touch on phones). One primary
   action per region. Consistent icon placement (16 px, leading). Labels are verbs. No oversized
   or full-width buttons on desktop.
3. **Information density.** Use the width. A 14 px base (13 px in dense tables), 32–36 px table
   rows, page gutters of 16–24 px. No empty hero areas.
4. **Compact and linear.** Prefer rows, inline key–value strips, horizontal stat lines and
   tables over a card per fact. Never a grid of big KPI cards.
5. **Proportions.** Dialogs are 400 / 560 / 720 px wide, side panels 400–560 px. Forms are as wide
   as their content (two columns on desktop where the fields pair up). Nothing stretches just to
   fill space.
6. **Screen-specific layouts** by archetype: work queue, record page, list/table, analytics,
   builder/settings, field form, map. Same design language, each with its own hierarchy.
7. **Responsive by design** for mobile (<640), tablet (640–1024), laptop (1024–1440) and desktop
   (>1440). Tables become row lists, filters become sheets, the sidebar becomes a drawer, actions
   move to a bottom bar. Never just shrink the desktop layout.
8. **Visual hierarchy** from weight and size first, colour last. Claro red marks the action and
   where you are, violet marks AI only, rose marks failure. Most text is neutral.
9. **Polished components.** Dropdowns, dialogs, tooltips, tabs, tables, filters and the sidebar
   are compact and consistent in size, position, focus and keyboard behaviour. Always use the
   shared component from `packages/ui`.
10. **Modern and specific, never generic** (`references/modern.md`). Passes its six-question test:
    the modern component for the job, every press answered, the keyboard (and `Ctrl K` once the app
    frame is in), one element from Claro's own work (inside the frame, its daylight line). And no AI-generated patterns: no generic dashboard template, gradients, glassmorphism,
    `rounded-2xl` cards everywhere, random shadows, oversized headings, emoji, decorative
    illustrations, centred-everything layouts, or the same layout on every screen.
11. **Design system consistency.** Tokens only: spacing, type, colour, size, radius, shadow and
    breakpoint. Reuse a component before creating one; a new one goes into `packages/ui` and
    Storybook first.
12. **Interaction states.** Every interactive element has hover, focus-visible, active, disabled,
    loading, empty, error and success states. Each is designed, not left to defaults.
