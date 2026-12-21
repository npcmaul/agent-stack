---
name: motion-craft
description: "Kinetic UI polish and physics-inspired motion discipline inspired by emilkowalski/skills and motion (Framer Motion): when NOT to animate, natural ease-out and spring physics, 1:1 gesture feel, prefers-reduced-motion, and 60fps LazyMotion budgets. Invoke strictly in the post-layout polish pass."
disable-model-invocation: true
---

# Kinetic Motion & Micro-Interaction Craft (`motion-craft`)

Curated from `emilkowalski/skills` (`animations.dev`) and `principle.md` Section 10 (*"physics-inspired motion that settles naturally"*).
Invoke this skill ONLY **after** layout, state logic, and accessibility work cleanly (Step 4: *"Make It Memorable"*).

## 1. First Rule: Know When NOT to Animate

- **Never animate high-frequency actions:** Keyboard shortcuts, command palette filtering, repetitive table row clicks, or rapid inline edits must feel instant (`0ms` delay).
- **Never block user input:** Animations must be interruptible; never lock buttons behind long decorative transitions.
- **Animate strictly with purpose:** Clarify spatial origin/destination (shared layout transitions, drawers, modals), confirm physical state settlement (toggles, toast/undo bars), or soften loading-to-live swaps.

## 2. Physics Curves, Springs & Timing Budgets

- **Default UI Transitions (`150ms - 250ms`):** Use strong **ease-out** curves (e.g., `cubic-bezier(0.22, 1, 0.36, 1)`) so elements arrive responsively and settle gently - avoid sluggish `linear` or slow `ease-in` on entrances.
- **Spring Physics (`motion/react`):** Prefer critically or slightly under-damped springs (`stiffness: 380-480`, `damping: 28-36`, `mass: 0.7-1.0`) for interactive sheets, popovers, pills, and tactile press feedback (`scale: 0.97` on press) rather than bouncy cartoon springs.
- **Exit Faster Than Enter:** Exits should be ~20-30% faster than entrances so departing UI gets out of the user's way immediately.

## 3. Performance & Accessibility Invariants

- **GPU-Composited Properties Only:** Animate strictly `transform` (`translate`, `scale`, `rotate`), `opacity`, and `clip-path`. Never animate `width`, `height`, `top`, `left`, or `margin` causing layout thrash.
- **Bundle & Frame Budget:** In React/Next.js, wrap apps in `LazyMotion` with `domAnimation` (`m.*` components) and use `useMotionValue` for scroll/drag updates to avoid React re-renders.
- **Mandatory Reduced Motion:** Honor `@media (prefers-reduced-motion: reduce)` and `<MotionConfig reducedMotion="user">` so every transition degrades cleanly to opacity/instant swaps without breaking state visibility.

## 4. Review Checklist (`/review-animations`)

Before handoff, verify: (1) zero layout-thrashing CSS properties, (2) zero uninterruptible or sluggish `> 350ms` UI transitions, (3) `prefers-reduced-motion` works cleanly, and (4) high-frequency operator controls remain instantaneous.
