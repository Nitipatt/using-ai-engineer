# Phase 2B & Phase 3: Frontend / UI Design Craft

Apply this reference whenever the task involves Frontend interfaces: web pages, dashboards, components, forms, modals, onboarding, empty states, or mobile screens.

## 1. Inspect Incumbent Visual Truth First

Before designing or planning UI tasks:
1. Check the repository for existing design docs (`DESIGN.md`, `PRODUCT.md`), theme tokens, CSS variables, Tailwind config, and existing components.
2. **Refinement vs. Redesign:**
   - **Refinement (default for existing apps):** Preserve incumbent visual identity, tokens, typography, and component patterns.
   - **New Surface / Greenfield:** Commit to a cohesive visual direction anchored to the product's real usage context.

---

## 2. Select Surface Mode

Every UI surface has one primary mode based on what user success looks like:

| Mode | Surfaces | Design Priority |
|---|---|---|
| **Persuade** | Landing pages, marketing, pricing, campaigns | Bold point of view, strong visual hierarchy, purposeful motion, clear conversion action. |
| **Operate** | App UI, dashboards, admin, forms, editors, settings, login | Scanability, keyboard/focus flow, low cognitive load, instant state feedback, precision and restraint. |
| **Read** | Docs, articles, changelogs, help centers, reports | Typography hierarchy, comfortable measure (65–75ch), clear scanning landmarks. |
| **Experience** | Portfolios, showcases, interactive media | Let the artifact lead from the first viewport; chrome recedes. |

---

## 3. Write `docs/[JIRA-XXX] - <Feature>/ui-design.md`

For any FE/UI task, create `ui-design.md` before `plan.md` (or alongside `brief.md` in Express Track; for tiny 1-file Express bugfixes, keep `ui-design.md` strictly scoped to the affected component and states — follow YAGNI and do not add unrelated new states outside the bug scope):

```markdown
> **JIRA:** [JIRA-XXX] - <Feature>
> **Owner:** <OWNER_NAME> <<OWNER_EMAIL>>
> **Branch:** `<BRANCH_NAME>`
> **Surface Mode:** <Operate | Persuade | Read | Experience>
> **Created:** <YYYY-MM-DD HH:MM> | **Updated:** <YYYY-MM-DD HH:MM>

# UI/UX Design Blueprint: <Feature>

## 1. Surface Mode & Visual Direction
- **Mode:** <Operate / Persuade / Read / Experience>
- **Visual System:** <Reuse existing tokens in `path/to/tokens` | New surface tokens>

## 2. Layout, Spacing & Typography Hierarchy
- **Layout Structure:** [Grid/flex structure, responsive breakpoints: mobile / tablet / desktop]
- **Spacing Rhythm:** [Tight internal grouping, generous section separation, more space above headings than below]
- **Typography:** [Heading scale, body measure 65–75ch, tabular-nums for numeric data]

## 3. Color & Elevation Tokens
- **Surfaces & Text:** [Backgrounds, primary/secondary text with >= 4.5:1 contrast, semantic status colors]
- **Elevation:** [Declare once: either 1px border OR soft offset shadow — never both on the same card]

## 4. Interactive State Matrix (Mandatory Coverage)
Every interactive view/component MUST implement and test all applicable states:
| Component / View | Default | Hover / Focus-Visible | Loading / Pending | Empty State | Error / Validation | Disabled |
|---|---|---|---|---|---|---|
| ... | ... | ... | ... | ... | ... | ... |

## 5. Accessibility & Copy Rules
- **Keyboard & Focus:** Logical tab order, visible focus rings themed to palette, semantic HTML/ARIA labels.
- **UX Copy:** Controls name their exact action; error messages state the problem and how to recover.
```

---

## 4. Craft Floor & Banned Anti-Patterns (Enforce in Plan & Implementation)

### Mandatory Quality Floor
- **Contrast:** Body/placeholder text `>= 4.5:1`, large text `>= 3:1`. On colored surfaces, tint secondary text from that hue rather than flat gray.
- **Spacing:** Tight groups, generous separation, more space above a heading than below it.
- **Typography:** Body measure `65–75ch`, balanced headings (`text-wrap: balance`), `tabular-nums` for numbers/tables.
- **Complete States:** Never ship only the happy-path state. Implement `hover`, `focus-visible`, `disabled`, `loading`, `error`, and `empty` states.
- **Browser Surfaces:** Theme focus rings, selection highlight, carets, and scrollbars consistently with the design system.

### Refused UI Anti-Patterns (Never Generate Unless Explicitly Requested)
- **No Kicker/Eyebrow Labels Above Headings:** Let the heading carry its own weight.
- **No Lazy Card Grids:** Do not structure pages as uniform cards of "emoji/icon + bold title + 2-line blurb", and never nest cards inside cards.
- **No Gradient Text or Decorative Glassmorphism:** Use weight and scale for emphasis.
- **No Thick Colored Side Borders:** Avoid `border-left: 4px solid ...` on cards or alerts.
- **No Emoji as UI Icons:** Use the project's SVG icon library with consistent stroke/weight.
- **No Ghost Cards:** Declare elevation once (border OR shadow, not both). Keep card radii `12–16px`; reserve pills for small badges/controls.

---

## 5. Visual & Browser Verification Gate (When Browser / DevTools Available)

Apply during the Phase 4 **Wave Verification Gate** (or Express Inline TDD) and **Phase 5/6** before claiming completion whenever `ui-design.md` exists and a live browser tool or Chrome DevTools MCP plus a runnable local preview/dev route are available. *(If no browser/DevTools tool or standalone preview route is available, record `Visual Verification: N/A (<reason>)` in `progress.md` — never fabricate visual checks. Always stop any temporary dev server started for verification before finishing.)*

1. **Responsive Viewport Audit:** Render the built/dev page at **Desktop (`1280×800` or `1440×900`)** and **Mobile (`375×812`)**. Confirm zero horizontal overflow, legible contrast, proper spacing rhythm, and no clipped or overlapping elements.
2. **Console & Network Cleanliness:** Confirm **zero uncaught console errors**, zero hydration/framework warnings, and zero unexpected `4xx`/`5xx` requests during normal interaction.
3. **Interactive State Matrix Walkthrough:** Exercise and visually inspect every applicable state declared in `ui-design.md` (`default`, `hover`, keyboard `Tab` `focus-visible` ring, `loading`, `empty`, `error`, and `disabled`).
4. **Log Evidence:** Record verified viewports, states exercised, and console cleanliness in `docs/[JIRA-XXX] - <Feature>/progress.md` (`## Wave Verification Log` / `## Verification Log`) and summarize in `README.md` (Phase 6). Fix any layout, focus, contrast, or console defect via Root-Cause Debugging + TDD before closing.
