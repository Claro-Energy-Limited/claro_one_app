# Modern, and unmistakably Claro

The owner, 2026-12-17: "the ui design is good but very generic, add modern touches, modern components, modern
dashboard design ... so it will always use the modern design". A screen that is correct but plain is **not done**.
Read this before designing any screen, and grade against the test at the end.

Modern here means: **fast to use, quiet around the work, every press answered, and something in it that could only be
Claro's.** It does not mean decoration. The numbers in `standards.md` still hold (density, sizes, colour by meaning).

## 1. The frame (every signed-in screen)

| Part | Do | Why |
|---|---|---|
| Ground and sheet | The menu sits on a ground one step darker; the screen is a sheet on it, 1 px border, 8 px radius, 8 px gap | The content comes forward. Linear made its sidebar "a few notches dimmer" for this (2026) |
| Menu | Grouped by the work, 32 px rows, its widths in `standards.md`; closes to the icon rail with the button or `[`. The choice is remembered | Vercel and Atlassian both moved from top tabs to a side menu that can be hidden |
| Close button | Always visible while the menu is open | Atlassian's testers could not find a collapse control that was hidden |
| Where you are | A raised row with a red icon. One only | Red marks the action and where you are, nothing else |
| Top bar, 48 px | Place on the left; search and notifications on the right. Page actions stay on the page | Atlassian: the side holds places, the top holds what works everywhere |
| Search or jump (`Ctrl K`) | Opens any screen and the common actions by typing a few letters. Arrow keys, Enter, Esc | The fastest way around for daily users. A new screen adds its entry in the same change |
| Account | Bottom of the menu: name, role, theme (system, light, dark), sign out | |
| Phone | Top bar and drawer; the main action in a bottom bar; 44 px targets | Vercel: one-handed use |

Only screens that exist, and that the person may open, are in the menu and in search.

## 2. Components to reach for first

Use these before a plain form, dropdown or table of facts. Shared ones only (`packages/ui`, Storybook first).

| The job | Plain | Use |
|---|---|---|
| Choose one of 2 to 4 | dropdown | segmented control, its marker slides |
| Choose one of a few that need explaining | dropdown | choice cards with one plain line each |
| A code | one text box | six boxes: moves on by itself, accepts a paste, sends when full |
| A long form | one page | steps, with a preview beside it that changes as they choose |
| Look at one row | a new page | side panel, the list stays where it was |
| Change one value | edit page | edit in place, saved at once, with Undo |
| Where a thing stands | a status word | a path: done, now, next, who it waits for |
| A number over time | a big number card | the number with a small line chart in the same row |
| Filters | a row of dropdowns | chips that say what is on ("State: Telangana"), each with a clear |
| Waiting | a spinner | a skeleton in the shape of what is coming; a reversible save shows at once |
| Done | "Success" | say what changed, mark the row for a moment, offer the next step |
| Nothing here | an empty table | one line why, and the one button that fixes it |

Look up the library at the version we use (Context7) before building one; Radix first, as now.

## 3. Motion

The table in amendment 20261216-1030 is the law: 120 to 250 ms, `transform` and `opacity`, only as an answer to a press,
nothing under "reduce motion". One exception: **one** opening movement on a page seen before the work starts (sign-in).

## 4. The one thing that is Claro's

Every screen has **one** element taken from the real subject, and the rest stays quiet. It must carry information, never
only decorate.
- Subject matter to draw from: the sun's path over a day, the panel array, a pump's water output, the striped sun of
  Claro's mark, the site's journey, the map of a district, a serial plate.
- Sign-in: the real sun-path chart of central India, with the sun where it is now; below the horizon it is cut into the
  stripes of the mark.
- The mark and colours follow the brand: Claro red (the accent token), black, white, neutral greys. No gradient, no glass, no glow.

Not this: a stock photo of panels, a leaf, a wave, a sun emoji, a blue and green "clean energy" palette.

## 5. The test

Each question gives its passing answer. Answer with that, its opposite, or "cannot judge" where the question allows it.

1. Hide the logo. Could this be any company's admin template? **Pass: no.**
2. Is there one element that comes from Claro's work and tells the person something? **Pass: yes.** Inside the frame, the
   frame's daylight line is that element, so a framed screen needs nothing more; sign-in and no access carry their own.
3. Does every press answer within 100 ms, with a change the eye can follow? **Pass: yes.** "Cannot judge" when only
   screenshots show it.
4. Can a daily user do the main job from the keyboard? **Pass: yes.** Once the app frame (task LG2) is committed, also: does
   `Ctrl K` reach the screen? Sign-in and no access are exempt.
5. Was a plain control (dropdown, long form, spinner, "Success") used where section 2 has a better one? **Pass: no.**
6. Does it hold up beside the product screen named in the screen spec's section 4, on its written points? **Pass: yes.**
   "Cannot judge" for a point you cannot see; never a comparison the spec does not write down. Name what looks older.

The failing answer on 1, 2 or 5 is a major defect; on 3, 4 or 6 a minor. "Cannot judge" is reported, never a defect.
Until the app frame is committed, a screen meant to sit inside it is not failed on question 2 or on `Ctrl K`.
When these questions change, the calibration of spec 20261208-1115 §5.5 is run again before the next screen review
(owed after the app frame's commit, with task LG2).

## Sources (read 2026-12-17)

- Linear: [how we redesigned the UI](https://linear.app/now/how-we-redesigned-the-linear-ui),
  [a calmer interface](https://linear.app/now/behind-the-latest-design-refresh).
- Vercel: [new navigation](https://vercel.com/changelog/new-dashboard-navigation-available),
  [its rollout](https://vercel.com/changelog/dashboard-navigation-redesign-rollout).
- Atlassian: [designing the navigation](https://www.atlassian.com/blog/design/designing-atlassians-new-navigation),
  [how it was built](https://www.atlassian.com/blog/design/how-we-built-a-navigation-that-works-for-everyone).
- They give no contrast ratios, key maps or phone sizes: those numbers here are ours, checked against WCAG 2.2 AA.

Designs age. When a screen's spec is written and this page is more than six months old, read the sources again and look
for newer ones first.
