# Falsification Audit Pointer (`handoff/FALSIFICATION_BRIEF.md`)

Use this zero-prose pointer whenever running a **Tier 2** (fresh-context review via **headless `agy -p` fast-path (`0` GUI switches)** or GUI Thread B for `> 200` net logic LoC / architecture / security-adjacent slices; `~2-3` min happy-path / `+1-2` min & `+2` GUI switches per `NEEDS_FIX` if using GUI Thread B) or **Tier 3** (fresh-context + cross-vendor CLI read-only audit inside a disposable detached worktree before a `One-Way Door`; `~5-10` min human budget).
**Deterministic Tier Trigger:** Run `bash <agent-stack-dir>/scripts/verify-hygiene.sh --base origin/main --json .` first; do **not** rely on LLM self-reported LoC when `audit_tier.recommended == "TIER_2_REQUIRED"`.
**Zero Post-Build Paraphrase:** Do **NOT** let Stage 2 `@orchestrator` rewrite acceptance criteria, paste design debates, or summarize builder chat history into this file.
The auditor inspects the raw Git diff and raw pre-build contracts directly.

## 1. Raw Machine Pointers & Pre-Build Contracts

- **Slice ID & Branch:** `<S1.x>` on `feat/<slice>`
- **Audit Tier & Reviewer Model:** `Tier 2 (fresh-context-thread)` | `Tier 3 (cross-vendor-cli: claude-opus-5-5-high | claude-sonnet-5-5-high)`
- **Reviewed Commit SHA:** `<git rev-parse HEAD>` (on Tier 2 re-audit, also diff `<prev_reviewed_sha>..HEAD`)
- **Raw Diff Command:** `git diff origin/main..HEAD`
- **Raw Pre-Build Contracts (Read Directly):** `AGENTS.md`, `handoff/BRIEF.md`, `DESIGN.md` (if UI), `docs/ROADMAP.md`
- **Tier 2 `NEEDS_FIX` Ownership & Re-Audit Rule:** Run local pre-check in Thread A first before opening Thread B. On `NEEDS_FIX`, dispatch L2 fixes strictly inside **Thread A** (never summon L2 builders inside Thread B), then **reuse Thread B** to re-audit `git diff <prev_reviewed_sha>..HEAD` plus all fixed mandatory gates below (open a new Thread C ONLY if fixes trigger a major redesign or `> 200` LoC delta).
- **Tier 3 Disposable Worktree Output Protocol:** Run audit inside a disposable detached worktree (`git worktree add --detach <disposable-worktree-path> HEAD`), keep the repo **100% read-only** by writing the review report strictly to **stdout or a temp file outside the repo** (e.g. `/tmp/tier3-review-<slice>.md`), verify `git status --porcelain` on the main checkout is empty FIRST, remove the detached worktree (`git worktree remove --force <disposable-worktree-path>`), and ONLY THEN copy the final verdict into `handoff/REVIEW.md`.
- **Tier 3 Human Worst-Case Fear (`~15-30s`, Tier 3 only):** `<1 sentence from operator: what is the worst failure you fear if this ships?>`

## 2. Mandatory Deterministic Gates Per Stack (Fixed Floor - Additive Only)

The auditor **MUST run all mandatory gates** for the slice's stack below.
The auditor **may add** extra adversarial commands or probes, and **MUST NOT remove or reduce** any mandatory gate.

- **All Stacks (Always Required):**
  - `bash <agent-stack-dir>/scripts/verify-hygiene.sh --base origin/main .`
- **`ts-react`:**
  - `npx tsc --noEmit`
  - Strict ESLint (`eslint.boundaries.mjs`) + unit/contract tests
  - `agent-browser` break-test (`loading`/`empty`/`error`/offline/`Undo` + `0` console errors)
- **`python-harness`:**
  - `ruff check .` + `mypy --strict .` + `pytest`
  - `promptfoo eval -c evals/promptfoo.yaml` (or `inspect eval` suite)
- **`python-ds`:**
  - `ruff check .` + `mypy --strict .` + `pytest` (including `tests/test_leakage_guard.py`)
  - `2x` consecutive pipeline run proving bit-identical report SHA-256
- **`hybrid`:**
  - Run the union of every active stack's mandatory gates above.

## 3. Auditor Mandate & Isolation Rules (Adversarial Falsification Only)

Break this change.
Treat `handoff/BRIEF.md` and `DESIGN.md` as **claimed intent, not infallible truth**: verify code against those contracts AND challenge unstated security, data-integrity, and edge-case invariants outside the brief.
Prove every finding with a real command run against the actual code, diff, or live artifact (repro command + actual output + why it violates contracts or invariants).
Drop any finding you did not execute and prove - ignore style, naming opinions, or speculative future risks.
**Zero findings is a valid result.**
**Memory & Graph Isolation:**
- **Banned (`second-brain`):** Do **NOT** query `second-brain` about the slice being audited (prevents re-injecting Stage 2 rationale); log any violation explicitly in `handoff/REVIEW.md`.
- **Allowed With Logging (`graphify` code-only):** Structural code blast-radius queries (`get_pr_impact`, `affected`, `get_neighbors`) are allowed; do **NOT** read indexed docs/handoff rationalization nodes, and record **every `graphify` query executed** in `handoff/REVIEW.md`.

## 4. Advisory Output Checklist (Tier 2 -> `handoff/REVIEW.md`; Tier 3 -> stdout/`/tmp/` first, then copy to `handoff/REVIEW.md` after worktree removal)

- **Audit Mode & Model:** `<same-thread | fresh-context-thread | cross-vendor-cli>` + exact model slug
- **Reviewed Commit SHA:** `<exact SHA>`
- **Mandatory Gates Executed (+ Added Probes):** exact command + exit code for every fixed stack gate and any extra probe
- **`graphify` Queries Executed (Tier 2/3):** exact list of every `graphify` tool call + arguments (or `none`)
- **Isolation Check:** main checkout `git status --porcelain` clean (Tier 3) + `second-brain` / docs-node violation (`none` or details)
- **Verified Findings (`0` allowed):** title, exact repro command, observed output, required behavior
- **Dropped Claims:** count + reason
- **Verdict:** `PASS` | `NEEDS_FIX` | `ESCALATE_BLOCKED`
