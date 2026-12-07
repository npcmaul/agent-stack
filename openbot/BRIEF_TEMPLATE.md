# Strategic Brief (`handoff/BRIEF.md`)

Complete this brief in `second-brain` before `@poteto` starts implementation.

## 1. One-Line Sanity Check

- **What we are building (1 sentence):**
- **Decision or workflow that changes if it succeeds:**
- **Measurable outcome metric (baseline -> target):**
- **Explicit kill criterion:**

## 2. Alexandr Wang 4-Step Stage

- **Current Stage:** `Memo` | `Fast PoC` | `Harden` | `Make It Memorable`
- **Named Real User:**
- **Launch-Blocking vs Good-Enough Thresholds:**

## 3. AI Project Health Scorecard (Gates A-H)

Any `RED` gate forces overall `RED`. PoC minimum: Gates A, B, C + Block 1 `GREEN`.

- **Gate A (Impact & Adoption):** `GREEN` | `YELLOW` | `RED`
- **Gate B (Data & Governance):** `GREEN` | `YELLOW` | `RED`
- **Gate C (QA / Evals):** `GREEN` | `YELLOW` | `RED`
- **Gates D-H (Production only - Safety, Day-2 Ops, Buy vs Build, Unit Economics, Vendor Volatility):** `N/A (PoC)` | `GREEN`

## 4. Slice Acceptance Criteria

- [ ] Concrete runtime command proving behavior works:
- [ ] Hygiene gate passes (`verify-hygiene.sh`):
- [ ] Cross-family `@interrogator` verdict (`PASS` in `handoff/REVIEW.md`):
