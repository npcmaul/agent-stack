---
schema: design-md/v1
project: "<project-name>"
design_genre: "quiet" # quiet | character | atmosphere | data | loud
real_world_benchmark: "<e.g., Linear / Stripe / Jamovi / awesome-design-md reference>"
taste_dials:
  DESIGN_VARIANCE: 5      # 1 (strict utilitarian grid) .. 10 (editorial/avant-garde)
  MOTION_INTENSITY: 4     # 1 (minimal micro-feedback) .. 10 (expressive choreography)
  VISUAL_DENSITY: 6       # 1 (airy gallery) .. 10 (high-density data cockpit)
tokens:
  color:
    bg: "oklch(0.97 0.006 85)"
    surface: "oklch(1.0 0 0)"
    surface_muted: "oklch(0.94 0.008 85)"
    ink: "oklch(0.18 0.01 160)"
    ink_muted: "oklch(0.46 0.01 160)"
    border: "oklch(0.88 0.008 85)"
    accent: "oklch(0.43 0.08 175)"
    ok: "oklch(0.48 0.11 150)"
    warn: "oklch(0.58 0.13 70)"
    danger: "oklch(0.50 0.17 25)"
  typography:
    display: "'Instrument Serif', Georgia, serif"
    sans: "'IBM Plex Sans', 'Plus Jakarta Sans', system-ui, sans-serif"
    mono: "'JetBrains Mono', ui-monospace, monospace"
    tabular_nums: true
  geometry:
    spacing_unit_px: 4
    radius_sm: "4px"
    radius_md: "8px"
    radius_lg: "12px"
  motion:
    library: "motion/react (LazyMotion)"
    default_ease: "cubic-bezier(0.22, 1, 0.36, 1)"
    spring_snappy: { stiffness: 420, damping: 32, mass: 0.8 }
    respect_reduced_motion: true
---

# Design Constitution (`DESIGN.md`)

Every generated screen, component, and UI review MUST read this file first (keep `<= 120` lines).
Lint with `npx @google/design.md lint DESIGN.md` when Node tooling is available.

## 1. Visual Identity & Anti-Slop Ban List

- **One Job Per Screen:** Anchor each primary view with one dominant Hero KPI or core action; avoid cluttered uniform 3-card feature walls.
- **Strict Visual Bans:** Zero generic purple/indigo gradients (`#6366f1`, `#8b5cf6`, `#a855f7`), zero raw default `Inter` font stacks, zero nested card-in-card slop, zero fake metrics (`99.99%` placeholder claims).
- **Strict Copy Bans:** Zero AI corporate clichés (`seamless`, `unleash`, `elevate`, `supercharge`, `delve`) and zero em dashes (`-` only); write concrete plain-English operator takeaways.

## 2. Product Experience, State Clarity & Break-Test Contract

- **System State Clarity:** Always show exact status (in-progress, succeeded, failed, remaining quota/counts, data freshness source) inside `aria-live="polite"` regions.
- **Reversibility:** Every destructive or triage state mutation MUST support immediate **Undo** or safe recovery.
- **Forgotten Edge States (Required Before Handoff):** Explicitly design and break-test `live`, `loading` (accessible skeleton + cancel/fallback), `empty` (clear next action), `error` (recovery command + Retry button), and `offline` (dropped network) states.
- **Multi-Screen Continuity:** Keep navigation placement, spacing rhythm, icon set, and copy tone identical across screens.

## 3. Habit-Forming UX & Onboarding Mechanics (`principle.md`)

- **Live-Value Onboarding:** Show working output within the first session (never dead-end on delayed emails).
- **Paved Path & Lazy Thumb:** Land directly on the primary action with smart pre-selected defaults; keep the core action 1-tap and thumb-reachable on mobile.
- **Bottomless Pit & Piggy Bank:** Eliminate dead-end screens by pairing every empty/finished state with a relevant next step; surface accumulated user progress/history.
- **Widget / Surface Priority (if applicable):** Design 2-second glance surface first, specific human notification second, full screen third.

## 4. Motion & Accessibility Contract (`emilkowalski` Standard)

- **When NOT to Animate:** Never animate high-frequency keyboard actions or repetitive table clicks; animate strictly to clarify spatial continuity, feedback, or state settlement.
- **Physics & A11y:** Use natural ease-out or damped springs; honor `prefers-reduced-motion: reduce`; enforce semantic `<main>`, native `<button type="button">` (zero clickable `<div>`/`<span>`), WCAG AA contrast, and keyboard focus rings.
