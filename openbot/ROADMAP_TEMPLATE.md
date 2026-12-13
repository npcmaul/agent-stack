# Slice Roadmap (`docs/ROADMAP.md`)

Keep this roadmap compact (`<= 60` lines) so every session reads a 1-screen execution map instead of monolithic history.
Generated during Alexandr Wang Step 2 (`playbooks/multi-phase-plan.md`) after any throwaway prototype (`playbooks/prototype.md`) settles novel `0 -> 1` design forks.
Archive completed milestones to `docs/archive/` once finished.

## Active Milestone: `<Milestone Name>`

- **Real-World Reference:** `<e.g., Jamovi UX parity / Linear triage / reference spec>`
- **Walking Skeleton Status:** `PENDING` | `VERIFIED`
- **Active Slice Limit:** `<= 400` net logic LoC per slice (split backend/frontend into `.a`/`.b` if larger)

| ID | Slice | Depends On | Est. Scope | Status |
|---|---|---|---|---|
| `S1.1` | Walking skeleton + shared contract tests + CI | `-` | `<= 300` LoC | `TODO` |
| `S1.2` | `<Next vertical slice>` | `S1.1` | `<= 350` LoC | `TODO` |
| `S1.3` | `<Follow-up slice>` | `S1.2` | `<= 350` LoC | `TODO` |

## Operator Interrupts & Mid-Stream Ideas

Insert new ideas or mid-stream scope changes here before the next Pre-Slice `/slice-grill` so they are sequenced cleanly without derailing an in-flight slice:

- *(none yet)*

## Status Legend

- `TODO` - Queued; starts with 1 round of `/slice-grill` before coding
- `GRILLING` - Frontier design options presented; awaiting operator `yes` or override
- `BUILDING` - `@poteto` executing `/poteto-mode` on `feat/<slice>`
- `PASS` - `@interrogator PASS` recorded + pushed via OpenBot 1-click approval
- `DEFERRED` - Explicitly parked by operator
