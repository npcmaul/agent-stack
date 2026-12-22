# Workflow Standard (`agent-stack` v3.1)

This document defines the canonical **Hybrid Physical 2-Layer** operating standard for `@npcmaul` across Product Discovery, Ultra-Taste UI/UX, Agent Harness Engineering, and Local-First Data Science.

## 1. Hybrid Physical 2-Layer Separation (`User <-> L1 -> L2`)

### Layer 1: Meta-Orchestrator & Verification Gate (`@orchestrator`, `gemini-4-neon-xhigh`)

The user interacts exclusively with `@orchestrator`, which enforces Executive Presence (Headline First, Story Before Specs, probabilities/data over hedging, plain dashes only):

1. **Discovery & Strategy Gate (`product-discovery`, `strategy-offer`, `fde-deploy`):**
   - Run the 5-Part Problem Filter, B2B Buyer-vs-User Mom Test, and 1-3 star competitor review mining before greenfield paid builds.
   - Stress-test strategy via the Opposites Game, How Cascade, Strip Value Judgments, 4 Offer Levers, 4 Startup Tests / PRV (`>= 90%` retention, CAC:ARR:EV), and RACE / Mosy 6 single-constraint diagnosis.
   - For FDE business deployments, inspect real messy inputs (PDFs/screenshots/threads) first, automate deterministically before adding LLMs, and deploy via shadow mode with a Revenue/Risk/Cost ROI business case.
2. **Curated `intent-grill` & Contracts:**
   - Run 1 compact frontier round of `2-4` zero-strawman options pre-polished via `/reframe` + `/sharpen` (real-world best reference as default).
   - Lock `handoff/BRIEF.md` (`<= 55` lines), root `DESIGN.md` (`<= 120` lines for UI work), and interruptible branch-tagged `docs/ROADMAP.md` (`<= 60` lines).
3. **Staged Branch Routing & L2-Isolated Verification-First Review:**
   - Default OpenBot routing is **sequential (`1` active Layer 2 bot at a time) + Pola A** (approve and merge verified Wave 1 slices into `main` before Wave 2 branches consume them), guided by `scripts/resource-guard.sh` hardware telemetry (`< 80%` RAM: hardware ceiling `2`; `80-89%`: warn + throttle to `1`; `>= 90%`: block heavy spawns). Manual parallel execution (`<= 2` bots) is an explicit exception requiring separate `git worktree` checkouts (see §3.4).
   - Audit every `L2 -> L1` Evidence Bundle (guided by the non-enforced `branch-handoff.schema.json` checklist) Verification-Artifacts-First (`verify-hygiene.sh --base origin/main`, `graphify` `get_pr_impact`, live runtime proof), write `PASS` or `NEEDS_FIX` (`MAX_RETRIES=3`, guided by the non-enforced `review.schema.json` checklist) to `handoff/REVIEW.md`, update `ROADMAP.md` & `FEATURE_MAP.md`, persist durable lessons to `second-brain`, and present a 1-Screen Headline Report + 1-Click Push.

### Layer 2: Autonomous Domain Branches (`gemini-pro-orchestrator` / `Orchestrator (Carbon)` - Direct Single-Context Default)

All three branches run **directly in one continuous context** by default (`1-hop`) to avoid the measured `3.82x` nested token tax; they may spawn `<= 2` disjoint subagents ONLY for `> 400` LoC splits, breadth-first sweeps, or parallel eval/hypothesis runs when RAM `< 80%`:

- **`@swe` (`45%` Priority):** Reads root `DESIGN.md` -> loads ONE visual skill (`taste-frontend` for landing/hero OR `impeccable-product` for complex apps/dashboards) -> `motion-craft` (`emilkowalski` physics springs & `prefers-reduced-motion`) -> `browser-verify-cli` (`agent-browser` break-test + 1 final screenshot) -> `comment-sicko` + `verify-hygiene.sh`.
- **`@harness` (`35%` Priority):** `harness-eval-boundary` (deterministic-before-LLM, fail-closed schemas, injection barriers) -> `memory-reliability` (bi-temporal trust, unresolved conflicts, dependency invalidation, SHA-256 anti-echo) -> `eval-hillclimb` (`Promptfoo` CI + `Inspect AI` trajectories) -> `mcp-builder` (`< 25` tools) + `skill-creator`.
- **`@ds` (`20%` Priority):** `ds-experiment-loop` (DS-STAR heterogeneous profiling + AIDE tree-search + local MLflow) -> `ds-repro-guard` (split-first zero leakage, 2x bit-identical SHA-256, counterfactual test-mutation check) -> `marimo-reactive` (DuckDB/Polars/reactive notebooks -> `uv`-locked `.py` modules) + `benchmark-checklist`.

## 2. Hard Guardrails & Invariants

- **Circuit Breaker (`MAX_RETRIES=3`):** Same premise `2x` -> `attack-the-premise`; same gate `3x` -> stop and escalate raw error evidence.
- **Anti-Cheating & Privacy:** `verify-hygiene.sh` + Git `pre-commit`/`pre-push` hooks block skips, `assert True`, lint/type suppressions, `.env`/keys/`openbot.db`, `/home/<user>` leaks, em dashes, direct `main` pushes, and `SKILL.md > 250` lines.

## 3. Enforcement Reality, Accepted Trade-Offs & Evolution Path (`Alternatif` -> `Opsi 3`)

This section is the single canonical source of truth for what is **machine-enforced today** vs. **advisory/LLM-dependent**, which gaps are deliberately accepted for initial workflow velocity, and the exact triggers to graduate to **Opsi 3** (Opsi 1 self-reported form validation is permanently rejected).

### 3.1 Real Automated Gates Today vs. Advisory Checklists

- **HARD-ENFORCED (OS / Script / Hook Automated):**
  - OpenBot sandbox cgroup containment: `MemoryHigh=9G`, `MemoryMax=11G`, `TasksMax=768` ([adapters/agy-openbot/openbot-sandbox](../adapters/agy-openbot/openbot-sandbox)).
  - Host RAM/swap check at OpenBot boot: `scripts/resource-guard.sh --check-spawn` runs automatically once when launching `openbot-sandbox`.
  - Git `pre-commit` (`--staged-only`) & `pre-push` hooks installed by `scripts/init-workspace.sh` -> `scripts/verify-hygiene.sh` (`6` checks: whitespace/conflicts, sensitive files, anti-cheat markers, lint/type suppressions, raw secrets across diff + per-commit history + initial push, repo-wide path/dash/skill hygiene; plus `origin`-only remote, protected `main`/`master` push blocks, `core.hooksPath` support, and deterministic `audit_tier` / `net_logic_loc` / `risk_paths` telemetry on `--base`).
- **ADVISORY / LLM-DEPENDENT (NON-ENFORCED TODAY):**
  - `core/contracts/branch-handoff.schema.json` and `core/contracts/review.schema.json` are **optional format checklists** guiding Layer 2 Evidence Bundles (Stage 5) and `@orchestrator`'s `handoff/REVIEW.md` (Stage 6); no runtime validator script checks them today.
  - Inter-bot `scripts/resource-guard.sh` checks before `@mention` or `invoke_subagent` (OpenBot AppImage has no pre-mention hook).
  - `<= 400` net logic LoC slice cap, `MAX_RETRIES=3` counter, `DESIGN.md` adherence, and running project test/eval suites before handoff (unless wired into the target project's own CI).
  - **OpenBot per-role skill scoping (`agent-roles.json` - Deferred Soft-Enforcement Debt):** Today `~/Work/openbot-sandbox/home/OpenBot/Agents/agent-roles.json` is not yet configured, so all 4 OpenBot bots run with `profile=all` (`33` manifest skills + `3` built-in OpenBot skills = `36`) and `manifest.json` per-role scoping is NOT enforced in OpenBot GUI.

### 3.2 Residual Gaps Deliberately Accepted for Initial Velocity (Brutally Honest)

Accepting `Alternatif` today trades away five machine guarantees in exchange for zero premature meta-work while building initial Two-Way Door slices:

1. **Silent Handoff Omission:** An L2 bot can omit a verification command or edit code after `@orchestrator` reviews without a hook failing; detection depends on **human Touchpoint 2 live smoke** (`30-60s` Tier 1, `2-3m` Tier 2, `5-10m` Tier 3) and target-repo CI tests.
2. **Single-UID Trust Boundary:** All 4 OpenBot bots share the same workspace UID, so OS permissions do not block an L2 bot from writing `handoff/REVIEW.md`; separation relies on prompt rules + human Touchpoint 2 visibility.
3. **Bypassable Local Hooks & Missing Target CI:** Local `.git/hooks/` can be bypassed via `--no-verify`, do not travel on `git clone`, and `scripts/init-workspace.sh` does not yet scaffold a portable `.github/workflows/` CI file into target project repos.
4. **No Pre-Mention RAM Interceptor:** OpenBot GUI `@mention` cannot be intercepted; runtime memory protection relies on the `9G`/`11G`/`TasksMax=768` cgroup plus `resource-guard.sh` inside test/build wrappers.
5. **Unscoped OpenBot Bot Profiles (`agent-roles.json` Soft-Enforcement Debt):** All 4 OpenBot agents currently receive `profile=all` instead of scoped `15-20` role profiles because UUID mapping lives in OpenBot GUI (`openbot.db`). **Resolution Triggers (whichever fires first):** (a) `>= 1` cross-branch skill misfire or Turn-1 context-pressure incident logged as `[SKILL_SCOPE_DRIFT]` in `handoff/GARDENING_QUEUE.md`, OR (b) the next manual OpenBot GUI bot-setup touchpoint - at which point map the 4 `agent-<uuid>` folders into `agent-roles.json` and re-run `scripts/install.sh`.

### 3.3 Evolution Path (`Alternatif` -> `Opsi 3`) & Explicit Triggers

Log every real handoff failure, omitted proof, or review friction as a `[HANDOFF_FRICTION]` row inside the active project's **`handoff/GARDENING_QUEUE.md`**.

- **Hard Build Triggers for Opsi 3 (whichever fires first):**
  1. **First real handoff failure** caught by Touchpoint 2 live smoke or project CI.
  2. **Before the first `One-Way Door`** (destructive DB migration, auth/security, payments/billing, or external production deploy).
- **3-Slice Checkpoint:** After **3 completed real slices**, run a `5`-minute audit of `[HANDOFF_FRICTION]` entries in `handoff/GARDENING_QUEUE.md`. If `0` handoff failures occurred, stay in `Alternatif` and keep shipping product; if recurring friction exists, implement only the Opsi 3 piece that eliminates it.
- **Target Opsi 3 Specification (4 Audited Invariants, Built Incrementally from Real Evidence):**
  1. **Machine-Generated Facts + LLM Judgment Split:** One script computes immutable facts directly from source (`reviewed_commit_sha`, git branch, net logic LoC, `verify-hygiene.sh` exit code, real file-hash SHA-256); LLMs fill only judgment fields (`open_tradeoffs`, `verdict`, `headline`, `blocking_issues`).
  2. **Unified Gate in `verify-hygiene.sh` + Portable Target CI (No SHA Paradox):** Add a compact check inside `verify-hygiene.sh` and scaffold a portable CI workflow into target repos (CI is the real hard gate; `pre-push` is fast local feedback). Verify **`reviewed_commit_sha` + zero non-`handoff/` code changes in `git diff --name-only <reviewed_commit_sha>..HEAD`** instead of the broken `head_sha == HEAD` check.
  3. **Single JSON SSoT -> Render-Only `REVIEW.md`:** Generate `REVIEW.md` directly from the JSON artifact (on-the-fly stdout/chat or CI diff-checked) so dual-file drift is impossible.
  4. **Tiered Enforcement (`door_type: two_way | one_way`):** Small Two-Way Door slices require only `4` core checks (`reviewed_commit_sha` code-clean, `verdict == PASS`, `retry_count <= 3`, hygiene `PASS`); full schema enforcement activates only for `one_way` doors. `resource-guard.sh` remains honest (cgroup + test/build wrappers).

- **Full Operational Manual:** See [GUIDEBOOK.md](GUIDEBOOK.md) for the complete Indonesian end-to-end journey, `33`-skill catalog, `DESIGN.md` craft rules, residual gap audit, and `20` anti-critique QnAs.

### 3.4 Concurrency Policy: Default Sequential + Pola A, Manual Worktree Exception, Suspension & Graduation

`scripts/resource-guard.sh` reports **hardware capacity** (`< 80%` RAM -> `max_concurrent=2`), whereas **OpenBot workflow default policy is sequential (`1` active Layer 2 bot at a time) + Pola A** (merge verified Wave 1 PRs into `main` before Wave 2 branches from `main`):

- **Why Default Sequential + Pola A (Honest Accounting):** Eliminates `7` parallel-specific failure modes (`.git/HEAD` & `.git/index` hijack, 2x `.venv`/`node_modules` RAM duplication, shared lockfile merge conflicts, shared `stash`/`config`/`refs`, same-branch checkout errors, stale worktrees, and split `graphify` indexing) while keeping PRs `<= 400` LoC and catching Wave 1 contract flaws via CI before Wave 2 builds on them. Accepted cost: **serial wall-clock latency (`T(S1.1) + T(S1.2)`)**, and non-parallel risks still remain (a single bot can still write outside the repo via absolute paths, ports/DB/`.env` remain shared OS-level, and schema design bugs still require review).
- **Manual Parallel Exception (`git worktree` + Preflight + Clean Check):** Permitted ONLY when all `5` conditions hold simultaneously:
  1. Both slices are `100%` file, config, lockfile (`pyproject.toml`/`package.json`), and localhost-port disjoint (`1` config owner per Wave in `docs/ROADMAP.md`).
  2. Interface contracts between Wave 1 and Wave 2 are frozen (still use **Pola A**: merge Wave 1 to `main` before starting Wave 2).
  3. Expected serial time saved exceeds worktree setup + extra review/rebase overhead.
  4. `scripts/resource-guard.sh` reports `GREEN` (`< 80%` RAM).
  5. Each bot gets its own sibling worktree (`git worktree add ../<repo>-wt-<slice> -b feat/<slice> main`) with an explicit absolute path in the brief; before Stage 6 audit, inspect `git worktree list --porcelain` and confirm `git -C <path> status --porcelain` is empty on the main checkout and all other active worktrees (note: non-Git filesystem writes outside repo directories still require containers; `agy` native `Workspace: "share"` remains `INCONCLUSIVE` until locally simulated).
- **Evidence-Based Suspension (Pause Parallel Exception Until Root Cause Closed):** Suspend manual parallel runs if `>= 1` CWD/path leak occurs into the main checkout or a neighbor worktree (resume only after preflight + path-ownership verification closes the leak), OR `>= 2` shared-file merge conflicts occur in `1` milestone, OR `>= 2` `resource-guard.sh BLOCKED` events (`>= 90%` RAM / `>= 60%` swap) or `>= 1` OOM kill occur during parallel execution.
- **Graduation Criteria (When to Promote Parallel to Official Support / Helper):** Unlock official parallel worktree tooling ONLY when BOTH hold: (a) `>= 3` logged `[SERIAL_BOTTLENECK]` rows in `handoff/GARDENING_QUEUE.md` prove serial latency materially blocks delivery, AND (b) `>= 2` consecutive manual worktree runs finish with `0` cross-worktree leaks, `0` shared-file merge conflicts, and peak RAM `< 90%` (`0` `BLOCKED`/OOM). Replace Pola A with Stacked PRs ONLY if `>= 2` times Wave 1 cannot be merged cleanly without Wave 2 or human gate pauses exceed `> 3x/day`.

### 3.5 Risk-Tiered Audit Policy & Falsification Protocol

In OpenBot's 1-thread flow, `@orchestrator` designs Stage 2 (`BRIEF.md`/`DESIGN.md`/`ROADMAP.md`) and reviews Stage 6 in the **same thread**, while `pstack/skills/interrogate` has `disable-model-invocation: true`.
Therefore, default Stage 6 review is **L2-Isolated Verification-First Review** (isolated from Layer 2 builder logs, NOT fresh context vs. the Stage 2 planner).
Escalate audit isolation strictly by risk tier:

| Risk Tier | Scope | Required Audit Mode & Human Budget | Mandatory Proof & Recording |
|---|---|---|---|
| **Tier 1 (Default)** | `Two-Way Door`, `<= 200` net logic LoC | **L2-Isolated Verification-First Review** (same thread; Touchpoint 2 **`30-60s`**) | Stack-specific deterministic gates (`verify-hygiene.sh`, `tsc`/`eslint`/`agent-browser`, `Promptfoo`/`mypy`, or `2x` SHA-256 + `test_leakage_guard.py`) + human Touchpoint 2 live smoke. |
| **Tier 2 (Escalated)** | `> 200` net logic LoC, architecture/schema changes, or security-adjacent code (flagged deterministically by `verify-hygiene.sh --base` `audit_tier`) | **Fresh-Context Audit (Headless `agy -p` Fast-Path [`0` GUI switches] OR GUI Thread B; `~2-3m` happy-path / `+1-2m` & `+2` GUI switches per `NEEDS_FIX`)** | Clear all deterministic gates & obvious issues in **Thread A** first (`0` switches), then run a fresh-context audit via **1-command headless `agy -p` fast-path** (zero GUI thread switching) or **GUI Thread B** using the zero-prose pointer `handoff/FALSIFICATION_BRIEF.md` (scaffolded from [`core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md`](../core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md)): raw `git diff origin/main..HEAD` + raw pre-build contracts (`AGENTS.md`, `BRIEF.md`, `DESIGN.md`, `ROADMAP.md`) + fixed mandatory stack gates (auditor may **add** commands, **never remove** them). Zero post-build paraphrase by Stage 2 `@orchestrator`, **ban `second-brain`**, allow code-only **`graphify`** blast-radius queries (`get_pr_impact`, `affected`, `get_neighbors` - forbid docs/handoff rationalization nodes) and log every `graphify` query in `handoff/REVIEW.md`. |
| **Tier 3 (High-Stakes)** | `One-Way Door` (destructive DB migration, auth/security, billing/payments, external production deploy) | **Fresh-Context + Cross-Vendor CLI Read-Only Audit (Disposable Worktree; Touchpoint 2 `~5-10m`)** | Create a disposable detached worktree (`git worktree add --detach <disposable-worktree-path> HEAD`), add 1 sentence of operator worst-case fear (`~15-30s`) to the `handoff/FALSIFICATION_BRIEF.md` pointer, run a fresh CLI session on a distinct model family (e.g. `agy --model claude-opus-5-5-high` or `claude-sonnet-5-5-high`) enforcing all fixed mandatory stack gates + additive probes (ban `second-brain`, allow code-only `graphify` with every query logged), **emit the review report strictly to stdout or `/tmp/tier3-review-<slice>.md`** (never write `handoff/REVIEW.md` inside the detached worktree or into the main checkout beforehand), verify clean `git status --porcelain` on the main checkout FIRST, remove the detached worktree (`git worktree remove --force <disposable-worktree-path>`), and THEN copy the verdict + exact model slug into `handoff/REVIEW.md`. |

- **Tier 2 `NEEDS_FIX` State Machine & Human Courier Accounting:**
  - **Pre-Escalation Gate (Thread A):** Finish local gates and obvious fixes inside `Thread A <-> L2` before opening Thread B so Thread B never wastes cycles on dirty diffs.
  - **Strict Thread Ownership:** **Thread A** owns design, all L2 fixes (`@swe`/`@harness`/`@ds`), `ROADMAP.md`/`FEATURE_MAP.md`/`second-brain` updates, and 1-Click Push; **Thread B** owns fresh-context audit only (read-only on code, writes `handoff/REVIEW.md`; **never summon L2 builders inside Thread B**).
  - **Re-Audit Rule (`Retry #1/#2`):** **Reuse Thread B** after Thread A fixes land (require `git diff <prev_reviewed_sha>..HEAD` + full fixed mandatory stack gates to prevent tunnel vision). Open a brand-new **Thread C** ONLY if a fix performs a major redesign (`attack-the-premise` architecture change or `> 200` LoC delta).
  - **Honest Manual Cost & Zero-Switch Fast-Path:** Using GUI Thread B costs `~2-3m` (`2` switches: `A -> B -> A`) on happy-path and adds **`+2` manual thread switches (`~1-2m`) per `NEEDS_FIX` retry** (`2` failed audits = `6` switches / `~6-10m`; `MAX_RETRIES=3` halts and escalates). **Fast-Path Promotion:** Prefer **1-command headless `agy -p`** directly from terminal for Tier 2 audits (`0` GUI thread switches) instead of waiting for manual `[AUDIT_FRICTION]` tags.
- **Audit Metadata in `handoff/REVIEW.md` (Advisory Checklist Today, Consistent With §3.1):** Record `audit_mode` (`same-thread` | `fresh-context-thread` | `cross-vendor-cli`), exact reviewer model slug, every Tier 2/3 **`graphify` query executed** (`graphify_queries_used` or `none`), main-checkout clean status verified BEFORE copying Tier 3 output into `handoff/REVIEW.md`, and any `second-brain` or docs-node rationalization violation (`context_leak_violation`), matching the non-enforced `core/contracts/review.schema.json` checklist.
- **Empirical Status of `invoke_subagent` (`INCONCLUSIVE` in OpenBot GUI):** Local host `agy` simulation (`TypeName="research"`) verified `NO_PARENT_HISTORY` and removal of `write_file`/`edit_file`, but `run_command` remained declared (refusal relied on system identity prompt, not a proven OS read-only errno) and OpenBot GUI subagent isolation has NOT been empirically simulated. Accordingly, `invoke_subagent` is labeled **`INCONCLUSIVE`**, omitted from `core/prompts/orchestrator.md`, and the official fresh-context paths are **headless `agy -p`** (zero GUI switches) or a **new thread**.
- **Calibration Triggers (log in `handoff/GARDENING_QUEUE.md` as `[AUDIT_FRICTION]`):**
  - `>= 1` defect that slipped past Tier 1 and was caught by Touchpoint 2 live smoke, CI, or production, **OR** `>= 1` defect caught by Tier 2/3 in a domain previously treated as Tier 1 -> lower the Tier 2 threshold (e.g., `200` -> `100` LoC or require fresh-context for that domain).
  - `3` consecutive slices with `0` additional defects found by escalated audits -> keep current tier thresholds unchanged.

### 3.6 End-to-End Theory of Constraints (ToC) Performance Audit

This section maps the real Hard vs. Soft control boundary, measured hybrid failure-to-pass cost, and the single structural bottleneck across **Mode A + Stages 0-7 + Pola A (Wave 1 -> Wave 2) + Tier 1/2/3 `NEEDS_FIX`**.

#### A. Unified Hard vs. Soft Control Map

| Stage / Path | Hard Control (OS / Git / Script Enforced) | Soft Control (LLM Compliance / Human Memory) | Daily Bypass Risk |
|---|---|---|---|
| **Mode A Fast Path** (`< 30` min Direct `agy`) | Git `pre-commit` (`--staged-only`) & `pre-push` -> `verify-hygiene.sh` (`6` checks + `audit_tier`). | `< 30` min classification; **post-Mode-A state sync** (`docs/FEATURE_MAP.md`, `ROADMAP.md`, `GARDENING_QUEUE.md`, `second-brain`, `graphify`). | Silent state drift across repeated quick fixes; mitigate with 1-line `docs/FEATURE_MAP.md` update ONLY when a boundary/contract/recurring bug changed. |
| **Stage 0** (Boot & Setup) | `systemd-run` cgroup (`MemoryHigh=9G`, `MemoryMax=11G`, `TasksMax=768`), boot `resource-guard.sh` (`>=90%` RAM / `>=60%` swap), symlinked `33` skills + `core.hooksPath` hooks. | **`agent-roles.json` (`profile=all`):** per-role manifest scoping (`15-20` skills) not enforced in OpenBot GUI (`36` skills/bot); manual `core/prompts/*.md` sync into `openbot.db`. | Cross-branch skill bleed and silent prompt drift vs. `openbot.db`. |
| **Stages 1-2** (Discovery, `intent-grill`, Contracts) | None at target-repo runtime. | 5-Part Filter, `BRIEF <= 55` L, `DESIGN <= 120` L, `ROADMAP <= 60` L, `<= 400` LoC split, `read_file` on `pstack` skills. | Skipping `/reframe`/`/sharpen` or scoping `> 400` LoC slices. |
| **Stage 3** (Routing & Pola A) | OS cgroup (`9G`/`11G`/`TasksMax=768`). | Sequential `1`-bot default + Pola A (Wave 1 merged before Wave 2), pre-`@mention` `resource-guard.sh` (no OpenBot GUI hook), 5 manual worktree rules. | Concurrent `@mention` in one checkout causing `.git/index` race. |
| **Stage 4** (1-Hop L2 Build) | `pre-commit` (`verify-hygiene.sh --staged-only`); stack tests/linters only if executed or wired in target CI. | `<= 400` LoC cap, `1-hop` default, `DESIGN.md` craft, mutually exclusive `taste-frontend` vs `impeccable-product`, `MAX_RETRIES=3`, single-UID `REVIEW.md` boundary. | Unrun live verifiers (`agent-browser`, `Promptfoo`, leakage guard) or local `--no-verify` when target repo lacks CI. |
| **Stage 5** (Hygiene & Evidence) | `verify-hygiene.sh --base origin/main` (**now emits deterministic `net_logic_loc`, `risk_paths`, and `audit_tier`**; automated on `pre-push`, manual before chat `@mention`). | `branch-handoff.schema.json` (`NON-ENFORCED`), `fact_fingerprints_sha256`, truthful proof summary. | Silent omission of runtime proofs before push. |
| **Stage 6** (Tier 1/2/3 Audit & `NEEDS_FIX`) | Deterministic `audit_tier` hint from `verify-hygiene.sh --base`; manual `git status --porcelain` at Tier 3. | Honoring `TIER_2_REQUIRED` escalation, Thread A pre-check, no L2 builder inside Thread B, `second-brain` ban, logging every `graphify` query in `REVIEW.md`, `review.schema.json` (`NON-ENFORCED`). | **Silent Tier Downgrade:** skipping Tier 2 on `> 200` LoC slices to avoid GUI thread ping-pong. |
| **Stage 7** (Touchpoint 2, Pola A Merge & Gardening) | `pre-push` hook (`origin`-only, `main`/`master` block, multi-commit secret + initial push scan); target CI if present. | Human smoke test, `ROADMAP`/`FEATURE_MAP` update, **all `4` manual friction tags** (`[HANDOFF_FRICTION]`, `[AUDIT_FRICTION]`, `[SERIAL_BOTTLENECK]`, `[SKILL_SCOPE_DRIFT]`), running `mine-transcripts.py`. | **Trigger Blindness:** evolution triggers never fire if human/LLM work around friction instead of logging tags. |

#### B. Real Performance Cost: Hybrid Failure-to-Pass Scenario (`Wave 1 Tier 2 + 1x NEEDS_FIX -> Pola A -> Wave 2 Tier 1`)

Anchored on local `agent-stack` benchmarks (`366.6s` / `~704k` tok per 1-hop `12`-check slice):

- **Wave 1 (`S1.1`, Tier 2 `> 200` LoC, `1x NEEDS_FIX`):** `intent-grill` (`2-3m`) + L2 build & Thread A pre-check (`7-11m`) + Tier 2 Audit #1 `NEEDS_FIX` (`4-6m`) + Thread A L2 fix (`4-6m`) + Tier 2 Re-Audit #2 `PASS` (`3-5m`) + Touchpoint 2 + Push/CI/Merge Pola A (`2-4m`) = **`~22-35m` wall-clock** (blocks Wave 2 start completely under Pola A).
- **Wave 2 (`S1.2`, `@swe`, Tier 1 `<= 200` LoC, `0` retry):** `intent-grill` + L2 build + Tier 1 review + Touchpoint 2 + Merge = **`~10-16m` wall-clock**.
- **Combined Totals:** **`~32-51m` total wall-clock** | **`~7-9m` active human time across `6` touchpoints** | **`4` GUI thread switches (`~13` clicks/pastes)** if using GUI Thread B (`0` GUI switches via headless `agy -p`) | **1x `NEEDS_FIX` marginal cost:** `+7-12m` wall-clock + `+2` GUI switches (plus idle human notification lag).
- **RAM & Context Peaks (`15 GiB` Host):** Wave 1 peaks at `~6-9 GiB` (`40-60%`, `GREEN`); Wave 2 `@swe` (`agent-browser` Chromium + dev server + OpenBot Electron + Omarchy) peaks at **`~8-11 GiB` (`55-73%`, close to `80%` `WARN` if host browser/IDE is open)**. Context risk concentrates in **Thread A accumulating cross-wave history** (`> 100k` tok) and L2 retry sessions (`~0.8-1.1M` tok cumulative).

#### C. Single Biggest Bottleneck & Leanest Structural Intervention

- **Single Biggest Bottleneck:** **Manual Human-Courier & Self-Reported Gate Gap at Stages 5-6** (self-reported `200` LoC/Tier classification coupled with `2-6` manual GUI thread switches creates a perverse incentive to silently downgrade Tier 2 slices to Tier 1, while manual 4-tag logging causes trigger blindness). Accelerating upstream Wave parallelism (breaking Pola A) before fixing Stage 5-6 only piles up human audit WIP.
- **Leanest Structural Intervention (Zero New Scripts, Net Rule Subtraction):**
  1. **Deterministic `audit_tier` Telemetry Inside Existing `verify-hygiene.sh --base`:** Computes `net_logic_loc`, `risk_paths`, and `TIER_1_DEFAULT` vs. `TIER_2_REQUIRED` directly from `git diff --numstat` (both text and `--json`), killing silent LLM LoC under-reporting with zero new scripts.
  2. **Zero-Switch Tier 2 Fast-Path + Leaner Rules:** Promote headless `agy -p` as an official first-class Tier 2 runner (`0` GUI switches, cutting the courier tax immediately without waiting for `[AUDIT_FRICTION]` logs), sync `[SKILL_SCOPE_DRIFT]` into `GARDENING_QUEUE_TEMPLATE.md` supplemented by `mine-transcripts.py`, and enforce a 1-line post-Mode-A `docs/FEATURE_MAP.md` update ONLY when boundaries/contracts/recurring bugs change.
