# Strategic Brief (`handoff/BRIEF.md`)

Keep active brief `<= 55` lines; archive finished milestones under `docs/archive/`.
Small local bug fixes (`< 30` min) may skip directly to the assigned Layer 2 branch.

## 1. Headline, 5-Part Problem Filter & Real-World Reference

- **1-Line Headline (what + for whom + outcome):**
- **5-Part Filter (`PASS` required for paid products):** Real pain (`Y/N`) | Reachable buyer/user (`Y/N`) | Existing manual workaround (`...`) | Willingness to pay (`...`) | Small wedge (`<= 1 wk`)
- **Real-World Best Reference (default baseline):**
- **Measurable Outcome (baseline -> target) & Explicit Kill Criterion:**

## 2. Strategy, Offer & Constraint Diagnosis (`principle.md`)

- **Unique Value (passes Opposites Game & How Cascade, zero value-judgment fluff):**
- **Offer / Economic Model:** `PRV SaaS (>=90% retention)` | `Outcome AI Service (4 Startup Tests)` | `FDE Internal Automation` | `Learning PoC`
- **Single Active Constraint (RACE / Mosy 6):** `Reach` | `Acquire` | `Convert` | `Expand` | `Reliability/Eval` | `Data/Pipeline`
- **B2B Mom Test / Evidence of Urgency:** `<recent specific incident, buyer vs user split, or 1-3 star competitor gap>`
- **Deterministic vs. LLM Scope:** `<boring code/API rules vs. narrow non-deterministic LLM judgment>`

## 3. Branch Allocation & Execution Mode

- **Active Layer 2 Branches:** `[ ] @swe (UI/UX + DESIGN.md)` | `[ ] @harness (Evals + Memory)` | `[ ] @ds (Data/ML Pipeline)`
- **Trust Ladder & Mode:** `Rung 1-3` | `Solo Evidence (2-Touchpoint OpenBot)` | `Team / Paid Production (Strict PR Gate)`
- **Wang Stage:** `1. Memo & intent-grill` -> `2. Throwaway Prototype + DESIGN.md + ROADMAP.md + Walking Skeleton` -> `3. Harden` -> `4. Make It Memorable`

## 4. Health Scorecard (Gates A-H; PoC min: A, B, C GREEN)

- **Gate A (Demand/Adoption):** `GREEN|YELLOW|RED` | **Gate B (Data/Governance):** `GREEN|YELLOW|RED` | **Gate C (QA/Evals):** `GREEN|YELLOW|RED`
- **Gates D-H (Paid Production only):** `N/A` | `GREEN`

## 5. Acceptance Checklist (2-Touchpoint Loop)

- [ ] `intent-grill` confirmed (`yes`, overrides, or roadmap interrupt) + `DESIGN.md` locked (if UI)
- [ ] Disjoint branch slice (`<= 400` net logic LoC) verified on live artifact + zero suppressions
- [ ] `verify-hygiene.sh --base origin/main` PASS (automated hook) + Evidence Bundle following `branch-handoff.schema.json` advisory checklist sent to `@orchestrator`
- [ ] L2-Isolated Verification-First Review `@orchestrator` `PASS` (with audit mode + model recorded) in `handoff/REVIEW.md` (guided by `review.schema.json` advisory checklist) -> 1-Screen Headline Report -> 1-Click Push
