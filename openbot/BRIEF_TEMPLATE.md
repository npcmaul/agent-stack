# Strategic Brief (`handoff/BRIEF.md`)

Keep this active brief compact (`<= 55` lines); archive finished milestone memos under `docs/archive/` to prevent read-tax bloat.
Small local bug fixes (`< 30` min) may skip this brief and start directly in `/poteto-mode`.

## 1. One-Line Sanity Check

- **What we are building (1 sentence):**
- **Real-world best reference (default baseline):**
- **Measurable outcome metric (baseline -> target):**
- **Explicit kill criterion:**

## 2. Trust Ladder, Execution Mode & Verifiability

- **Trust Ladder Rung:** `Rung 1 (In-the-Loop)` | `Rung 2 (Local Verification + Feature Map)` | `Rung 3 (Hard CI + Shared Contract Tests)`
- **Execution Mode:** `Solo Evidence Mode (Seamless OpenBot 2-Touchpoint: /slice-grill + 1-Click Push)` | `Team / Paid Production Mode (Strict PR Gate)`
- **Programmatic Verifiability:** `High (CLI / Tests / Live App / Formal Proof)` | `Low (Requires Human Judgment)`

## 3. Alexandr Wang 4-Step (With Integrated Prototyping & Roadmap)

- **Current Stage:**
  1. `Memo & Sharpened Grill` - 1 real user + `/slice-grill` (`/reframe` + `/sharpen` Design Tree with real-world defaults)
  2. `Fast PoC (Throwaway Prototype -> Roadmap -> Walking Skeleton)` - for novel `0 -> 1` UX/behavior forks with no precedent, run `playbooks/prototype.md` (`exhaust-the-design-space`, 2-3 throwaway variants in a scratch dir -> pick direction -> discard scratch); lock interruptible slices in `docs/ROADMAP.md` (`playbooks/multi-phase-plan.md`); build 1 thin end-to-end Walking Skeleton
  3. `Harden` - slice-by-slice execution (`<= 400` net logic LoC), shared contract tests, `GARDENING_QUEUE.md` enforcement
  4. `Make It Memorable` - UX feel, speed, zero-friction delight
- **Named Real User:**
- **Prototype Fork Settled (if `0 -> 1`):** `N/A (proven reference)` | `<chosen variant + scratch discarded>`

## 4. AI Project Health Scorecard (Gates A-H)

Any `RED` gate forces overall `RED`.
PoC / Solo Evidence minimum: Gates A, B, C `GREEN`.

- **Gate A (Impact & Adoption):** `GREEN` | `YELLOW` | `RED`
- **Gate B (Data & Governance):** `GREEN` | `YELLOW` | `RED`
- **Gate C (QA / Evals):** `GREEN` | `YELLOW` | `RED`
- **Gates D-H (Production / Team only):** `N/A (Solo Evidence)` | `GREEN`

## 5. Slice Acceptance Checklist (Seamless OpenBot Loop)

- [ ] Pre-Slice `/slice-grill` confirmed (`yes`, overrides, or roadmap interrupt) before coding
- [ ] Atomic slice scope (`<= 400` net logic LoC; split `.a`/`.b` if larger)
- [ ] Live artifact proof executed (`principle-prove-it-works`) + `docs/FEATURE_MAP.md` kept concise/indexed
- [ ] Hygiene gate passes (`scripts/verify-hygiene.sh --base origin/main`)
- [ ] Cross-family `@interrogator` verdict `PASS` in `handoff/REVIEW.md` + status updated in `docs/ROADMAP.md`
- [ ] 1-Screen Evidence Report shown in OpenBot -> 1-Click Push approved -> auto next-slice `/slice-grill`
