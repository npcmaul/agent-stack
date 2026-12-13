# Project Agent Contract (`backnotprop/pstack` + Seamless OpenBot 2-Bot `agy`)

## 1. Two-Layer Workflow & Boundaries

1. **Strategic Layer (Pre-Execution, Alexandr Wang 4-Step):**
   - Qualify scope, real-world best reference, and kill criterion in `handoff/BRIEF.md` (keep `<= 55` lines; archive completed milestones to `docs/archive/`).
   - For novel `0 -> 1` UX/behavior forks with no precedent, run `playbooks/prototype.md` (`principle-exhaust-the-design-space`, 2-3 throwaway variants in a scratch dir -> pick direction -> discard scratch) before locking `docs/ROADMAP.md` (`playbooks/multi-phase-plan.md`).
   - **Solo Evidence Mode (Default):** Human steering happens at **two seamless OpenBot touchpoints** (Pre-Slice `/slice-grill` and Post-Slice 1-Screen Evidence Report + 1-Click Push), eliminating heavy external GitHub PR ceremonies. Direct pushes to `main` and `.github/workflows/` edits remain blocked by Git hooks and PAT scope.
2. **Execution Layer (In-Repo, Unmodified `backnotprop/pstack` + `/slice-grill`):**
   - Start every queued slice in `docs/ROADMAP.md` with 1 frontier round of `/slice-grill` (`/reframe` + `/sharpen` polished real-world defaults).
   - Execute with unmodified `pstack` (`/poteto-mode`, 60 skills, 24 principles, `/architect`, `/tdd`, `/correct`, `/statechart`, `/interrogate`, `/no-comments`).
   - Map Cursor idioms to `agy` via `~/Projects/github/npcmaul/agent-stack/pstack/docs/harness/antigravity.md`.

## 2. Verification-First, Read-Tax Hygiene & Hard Constraints

- **No Meat Proxy & Lean Context:** Keep `docs/ROADMAP.md` (`<= 60` lines) and `docs/FEATURE_MAP.md` indexed so agents do not burn context reading monolithic history; archive `WEEDED` rows out of `handoff/GARDENING_QUEUE.md`.
- **Hard Enforcement > Soft Rules:** Encode recurring anti-patterns (`Count >= 2` in `handoff/GARDENING_QUEUE.md`) into shared contract tests, strict types, linters, or Git hooks so bug classes cannot repeat across slices.
- **Atomic Slices (`<= 400` net logic LoC):** Keep every slice small and trivially revertible; split large vertical slices into `.a` (backend/contracts) and `.b` (frontend/UI).

## 3. OpenBot 2-Bot Seamless Loop (100% `agy`, Cross-Family)

- **`@poteto`** (`claude-sonnet-5-5-high` / `claude-opus-5-5-high`): runs `/slice-grill` before coding -> builds on `feat/<slice>` -> verifies live artifact -> `/no-comments` -> `verify-hygiene.sh --base origin/main` -> hands off to `@interrogator`. After `@interrogator PASS`, presents a **1-Screen Evidence Report** (diff stat, top `@interrogator` fix, live smoke/URL/screenshot) and waits for **1-Click Push** in OpenBot. Once pushed (and squash-merged via `gh` when configured), pulls `main` and immediately opens `/slice-grill` for the next `TODO` slice in `docs/ROADMAP.md`.
- **`@interrogator`** (`gemini-4-neon-xhigh`): fresh-context cross-family adversarial reviewer running `/interrogate`, `/blast-radius`, `/correct`, `comment-sicko`, and `/unslop`; writes `PASS` or `NEEDS_FIX` + 1-line Top Finding Fixed to `handoff/REVIEW.md`, appends systemic patterns to `handoff/GARDENING_QUEUE.md`, and on `PASS` updates the slice status directly in `docs/ROADMAP.md` and `docs/FEATURE_MAP.md`.

## 4. Host Guardrails

- **15 GiB RAM Turn-Taking:** Only one bot runs heavy builds or test suites at a time; hand off sequentially via `@mention`.
- **Circuit Breaker (`MAX_RETRIES=3`):** After 2 failures with the same premise, apply `principle-attack-the-premise`; after 3 failures on the same gate, stop and escalate raw error evidence.
- **Anti-Cheating:** Never delete tests, inject skip/xfail markers, weaken assertions, or add lint/type suppressions (`@ts-ignore`, `eslint-disable`, `# type: ignore`, `# noqa`).
- **Strict Sandbox:** Stay inside this project workspace; never read or print `.env` secrets or host credentials.
