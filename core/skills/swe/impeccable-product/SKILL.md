---
name: impeccable-product
description: "Product-app and dashboard design operations inspired by pbakaus/impeccable and principle.md: OKLCH color systems, /shape /critique /audit /polish passes, System State Clarity, Undo reversibility, multi-screen continuity, 6 habit-forming UX mechanics, and break-testing."
---

# Product-App UI/UX Craft & Audit (`impeccable-product`)

Curated from `pbakaus/impeccable` and `principle.md` Sections 9-10.
Use this skill for **complex interactive web apps, SaaS dashboards, internal tools, and design-system refactors** (load instead of `taste-frontend` to avoid overlap; always run the Section 4 audit pass before handoff).

## 1. Read `DESIGN.md` & Enforce Structural Discipline

- Read root `DESIGN.md` first; derive all colors strictly from its OKLCH CSS custom properties (`--bg`, `--surface`, `--accent`, `--ok`, `--warn`, `--danger`), spacing scale, and typography tokens.
- **One Job Per Screen (Data & Quiet Craft):** Anchor dashboards on ONE clear Hero KPI paired with a plain-English diagnostic/coaching takeaway rather than uniform grids of equal-weight boxes. Use rings, gauges, progress bars, or tabular monospace deltas where numbers drive action.
- **Multi-Screen Continuity:** Keep sidebar/header navigation, button hierarchy, spacing rhythm, icon set, and copy tone strictly consistent across every route.

## 2. Eliminate Design Theater: State Clarity, Reversibility & Edge States

Real perceived premium value comes from concrete proof that the app respects user effort:
- **System State Clarity:** Always show exact status (saving, synced, failed, remaining quota/counts, data source freshness) with `aria-live="polite"` announcements.
- **Reversibility:** Every triage decision, delete, archive, or batch mutation MUST support working **Undo** or non-destructive recovery.
- **Forgotten Edge States (Mandatory):** Craft every screen's `loading` (accessible skeleton + cancel/fallback), `empty` (human copy + primary recovery CTA), `error` (clear diagnosis + Retry/fallback action turning failures into trust via the service recovery paradox), and `offline` state. Zero dead ends.

## 3. Habit-Forming Product Mechanics (`principle.md`)

Apply deliberately where aligned with user value (never dark patterns):
- **The Paved Path & Lazy Thumb:** Land directly on the core action with smart pre-selected defaults; keep primary controls 1-tap and thumb-reachable on mobile.
- **Live-Value Onboarding:** Demonstrate working output immediately during first run.
- **Bottomless Pit & Piggy Bank:** Pair completed/empty states with a helpful next pathway; visibly reflect accumulated user progress, filters, or saved context.

## 4. `/critique` & `/audit` Pass (Before Handoff)

Check every changed view before calling `browser-verify-cli`:
1. Zero banned purple/indigo defaults, zero raw `Inter`, zero `<div onclick>` or `role="button"` hacks, zero missing `type="button"`.
2. Keyboard tab order, visible `:focus-visible` rings, WCAG AA contrast, and clean mobile (`375px`) + desktop (`1440px`) layouts.
3. Run `npx @google/design.md lint DESIGN.md` when available.
