# Falsification Audit Brief (`core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md`)

Use this minimal, zero-rationalization brief whenever running a **Tier 2** (fresh-context review for `> 200` LoC / architecture / security-adjacent slices) or **Tier 3** (fresh-context + cross-vendor CLI read-only audit before a `One-Way Door`).
Do **NOT** paste Stage 2 design debates, justification prose, or builder chat history into this brief.

## 1. Scope & Raw Diff (Machine Inputs Only)

- **Slice ID & Branch:** `<S1.x>` on `feat/<slice>`
- **Audit Tier & Reviewer Model:** `Tier 2 (Fresh-Context)` | `Tier 3 (Fresh-Context + Cross-Vendor CLI: claude-opus-5-5-high | claude-sonnet-5-5-high)`
- **Reviewed Commit SHA:** `<git rev-parse HEAD>`
- **Raw Diff Command:** `git diff origin/main..HEAD`

## 2. Acceptance Criteria & Verification Commands (No Design Rationalization)

- **Observable Done Criteria (from `handoff/BRIEF.md` / `DESIGN.md`):**
  1. `<concrete testable requirement 1>`
  2. `<concrete testable requirement 2>`
- **Executable Verification Commands to Run / Falsify:**
  - `bash ~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh --base origin/main .`
  - `<stack test / tsc / mypy / promptfoo / agent-browser / leakage guard command>`

## 3. Auditor Mandate (Adversarial Falsification Only)

Break this change.
Prove every finding with a real command run against the actual code, diff, or live artifact (repro command + actual output + why it violates the acceptance criteria or invariants).
Drop any finding you did not execute and prove - ignore style, naming opinions, or speculative future risks.
**Zero findings is a valid result.**

## 4. Required Output (Record in `handoff/REVIEW.md`)

- **Audit Mode & Model:** `<same-thread | fresh-context-thread | cross-vendor-cli>` + exact model slug
- **Reviewed Commit SHA:** `<exact SHA>`
- **Verified Findings (`0` allowed):** title, exact repro command, observed output, required behavior
- **Dropped Claims:** count + reason
- **Verdict:** `PASS` | `NEEDS_FIX` | `ESCALATE_BLOCKED`
