# Complete Operational Guidebook (`agent-stack` v3.1.1 - English-Only)

This guidebook is the canonical operational manual for **`agent-stack` v3.1.1** (Seamless Single-Channel 2-Layer, 4-Bot Dual-Tier Gemini, `33` Curated Skills, `DESIGN.md` Ultra-Taste UI/UX, deterministic Harness & DS gates, `90%` hardware guard) on a solo Omarchy Linux workstation (`15 GiB` RAM, `16` threads, RTX 2050 `4 GB` VRAM, strict zero-billing first).
Every prompt, skill, contract, inter-agent handoff, channel message, and audit output in this workflow is **100% English-only** using plain dashes (`-`).

---

## 1. Empirical Architecture Truths (Earned Locally)

1. **Direct 1-Hop Beats Nested 2-Hop:** In isolated `agy` benchmarks (`12` checks), `L1 -> L2 Sub-Orchestrator -> 3x L3` tied at `12/12` while burning `3.82x` tokens (`2.69M` vs `704k`), `4.17x` turns (`50` vs `12`), and running `68.4%` slower (`617.3s` vs `366.6s`). Layer 2 branches (`@swe`, `@harness`, `@ds`) execute **1-hop in one continuous context** by default (`<= 2` disjoint subagents ONLY for `> 400` LoC splits/sweeps/parallel evals when RAM `< 80%`).
2. **33 Compact Skills Beat 129 Bloated Skills (`-74.4%`):** Local A/B testing on `flash` showed `3` focused skills lifted pass rates from `9/12` (`75%`, purple/Inter slop + `# noqa`) to `12/12` (`100%`, `+25 pp`, `0` suppressions) with `9.2%` fewer tokens. All `17` authored `core/skills/` auto-load in `agy`; the `16` vendored `pstack/` skills stay verbatim read-only and load on-demand via `read_file ~/.agents/skills/<name>/SKILL.md`.
3. **Plugin Isolation Saves `~22.7k` Cold Turn-1 Tokens:** `scripts/install.sh --isolate-host-plugins` moves `vercel-plugin` and `data-agent-kit-plugin` to `~/.gemini/config/plugins-disabled/`, leaving `second-brain` (`9` tools) and `graphify` (`12` tools) = `21` active tools (`<= 25`).
4. **Visionary User / Reality-Translator Agents:** The user is free to pitch raw, ambitious, or delusional ideas; every agent (`@orchestrator` and all Layer 2 branches) MUST refuse, challenge, or reframe specs violating outcomes, `15 GiB` hardware limits, economics, or technical reality.
5. **Verified OpenBot `0.92.0` Runtime Reality:** Code-level audit of `OpenBot-0.92.0-x86_64.AppImage` (`resources/app.asar`) proved:
   - **Hard-enforced:** `<= 2` active assignments per channel, native `workspace:<abs-dir>` & `browser` mutex on `channel_assign`, `8`-assignment per-root cap, `2,000`-char `agentDescription` & channel-instructions cap, `INPUT_LIMITS.agentSkills = 32`, and `MemoryHigh=9G` / `MemoryMax=11G` / `TasksMax=768` cgroup.
   - **Tool-only delegation:** Plain-text `@swe` does NOT trigger bots; `@orchestrator` pairs line-1 visibility headers (`[@user]`/`[@swe]`/`[@harness]`/`[@ds]`) with native `channel_assign(..., resources: ["workspace:<abs-dir>"])` via [adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md](../adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md).
   - **Soft-enforced platform limit:** OpenBot `0.92.0` has zero native internal channel sender-ACL hooks (`projection_messaging_allowed_senders` is external-messaging only). Blocking direct user turns on L2 bots relies on `leadAgentId = @orchestrator` + `CHANNEL_INSTRUCTIONS.md` + L2 1-line refusal guards.

---

## 2. Execution Mode Comparison

| Dimension | Mode A: Direct `agy` CLI | Mode B: OpenBot 4-Bot Single-Channel (Active) | Mode C: Hermes `v1.0.2+` (Post-`2027-01-09`) |
|---|---|---|---|
| **Status** | **ACTIVE** (fast local fixes `< 30m`) | **ACTIVE** (full products, UI, harness, DS) | **PROTOTYPE / GATED** (`6` gates required) |
| **Topology** | 1 terminal `agy` session | Single channel: `User <-> @orchestrator` -> `channel_assign` -> L2 | 4 headless profiles (`dashboard.sessions: gateway`) |
| **Models** | `gemini-4-neon-xhigh` or `gemini-pro-orchestrator` | L1 `gemini-4-neon-xhigh`; L2 `gemini-pro-orchestrator` (`Orchestrator Carbon`) | Same dual-tier Gemini roster |
| **Containment** | Local + `resource-guard.sh` + Git hooks | `systemd-run` (`9G`/`11G`/`TasksMax=768`) + `workspace:` mutex + hooks | Docker `6144 MB` / `4 CPU` + `cp -a` skills |
| **Post-Fix Sync** | Add 1 line to `docs/FEATURE_MAP.md` ONLY if boundary/contract changed | `@orchestrator` updates `ROADMAP.md`, `FEATURE_MAP.md`, `second-brain` | Same via `core/` parity |

---

## 3. End-to-End Zero-Terminal Customer Journey (Stages 0-7)

For quick local bug fixes `< 30` min in an existing repo (Mode A), skip Stages 1-2, prove the fix on the real artifact, pass `verify-hygiene.sh`, and add 1 line to `docs/FEATURE_MAP.md` only if a boundary/contract changed.

### Stage 0 - One-Time Machine Setup & Channel Creation
1. Sync host & sandbox once: `bash ~/Projects/github/npcmaul/agent-stack/scripts/install.sh --isolate-host-plugins` and verify `bash scripts/smoke-test-benchmark.sh` (`100/100`).
2. Launch OpenBot via `bash adapters/agy-openbot/openbot-sandbox`.
3. For each new project (**zero manual terminal bootstrapping**): create one project channel in OpenBot GUI with all 4 bots, set **Lead = `@orchestrator`**, attach a **brand-new empty folder** (`channel.folders`), and paste [adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md](../adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md).

### Stages 1-2 - Automatic Validate-First Critique, Live Research & Adaptive `intent-grill` (Touchpoint 1, `1-2m`)
Triggered automatically with **zero workflow commands** whenever `! -f handoff/BRIEF.md` OR you pitch a major raw idea:
1. **Dunning-Kruger Critique + Live Research (`0` files written):** `@orchestrator` attacks weak premises (`5-Part Problem Filter`, `Opposites Game`, `15 GiB` / economic / technical limits) and runs real external/technical research (competitors, 1-3 star gaps, workarounds, feasibility) BEFORE asking questions.
2. **Adaptive `intent-grill`:** `@orchestrator` reads `~/.agents/skills/{reframe,sharpen}/SKILL.md` and presents 1 round (`2-4` zero-strawman options, real-world defaults, line 1 `[@user]`).
3. **Validate-First Auto-Scaffold:**
   - Reply **`kill`** -> stops cleanly with **`0` junk files** in the project directory.
   - Reply **`yes`** (or overrides like `Q1: B`) -> `@orchestrator` auto-detects stack (`ts-react` | `python-harness` | `python-ds` | `hybrid`), runs `scripts/init-workspace.sh <dir> --stack <stack> --init-git` (initializing `.git` on `main` + active `pre-commit`/`pre-push` hooks), and locks `handoff/BRIEF.md` (`<= 55` L), `DESIGN.md` (`<= 120` L if UI), and `docs/ROADMAP.md` (`<= 60` L).

### Stage 3 - Single-Channel Sequential Routing & Hardware Guard
- Default policy is **sequential `1` L2 bot per turn + Wave-1-First Merge** (merge verified Wave 1 to `main` before Wave 2 branches).
- `@orchestrator` places `[@swe]`, `[@harness]`, or `[@ds]` on line 1 and delegates via `channel_assign(..., resources: ["workspace:<abs-dir>"])` (enforcing OpenBot's hard single-workspace mutex). Manual parallel `<= 2` requires separate `git worktree` checkouts and RAM `< 80%` (see [WORKFLOW_STANDARD.md §3.4](WORKFLOW_STANDARD.md#34-concurrency-policy-default-sequential--wave-1-first-merge-manual-worktree-exception-suspension--graduation)).

### Stage 4 - Direct 1-Hop Layer 2 Execution (`<= 400` Net Logic LoC on `feat/<slice>`)
- **`@swe` (`45%`):** `DESIGN.md` -> load ONE visual skill (`taste-frontend` for landing/hero OR `impeccable-product` for complex apps/dashboards) -> `motion-craft` -> `browser-verify-cli` (`agent-browser` break-testing live/loading/empty/error/offline/Undo + 1 final screenshot; never `playwright-mcp`) -> `tsc --noEmit`, `eslint.boundaries.mjs`, `comment-sicko`.
- **`@harness` (`35%`):** `harness-eval-boundary` (deterministic before LLM, fail-closed, injection barriers) -> `memory-reliability` (bi-temporal trust, unresolved conflicts, invalidation, SHA-256 anti-echo) -> `eval-hillclimb` (`Promptfoo` YAML `pass_rate == 1.0` + `Inspect AI`) -> `mcp-builder` (`< 25` tools) + `skill-creator` -> `ruff`, `mypy --strict`, `pytest`, `hypothesis`.
- **`@ds` (`20%`):** `uv` + DuckDB/Polars + `marimo` + MLflow -> `ds-experiment-loop` (DS-STAR + AIDE) -> `ds-repro-guard` (seeded split first, `2x` bit-identical SHA-256, counterfactual float leakage test in `tests/test_leakage_guard.py`) -> `marimo-reactive` + `benchmark-checklist` (`read_file`).

### Stage 5 - Hygiene Gate & Deterministic `audit_tier`
L2 runs `bash ~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh --base origin/main --json <dir>` (blocking cheats, suppressions, modern secrets across multi-commit history, path leaks, em dashes, and emitting deterministic `audit_tier`: `TIER_1_DEFAULT` vs `TIER_2_REQUIRED` from `net_logic_loc > 200` or sensitive `risk_paths`) and returns an Evidence Bundle via `channel_result` (advisory `branch-handoff.schema.json` checklist).

### Stage 6 - Risk-Tiered Verification-First Audit (`MAX_RETRIES=3`)
- **Tier 1 (`<= 200` LoC Two-Way Door; Touchpoint 2 `30-60s`):** L2-Isolated Verification-First Review in channel + deterministic gates + human smoke test.
- **Tier 2 (`> 200` LoC / architecture / security-adjacent; `~2-3m` happy-path):** Clear local gates in Thread A first, then run fresh-context falsification via **headless `agy -p` fast-path (`0` GUI switches)** or GUI Thread B (`+2` switches / `+1-2m` per `NEEDS_FIX`; fixes always in Thread A, reuse Thread B on `git diff <prev_sha>..HEAD` + full gates; Thread C only on `> 200` LoC redesign) using zero-prose `handoff/FALSIFICATION_BRIEF.md` (fixed per-stack mandatory gates, additive-only; ban `second-brain`; allow code-only `graphify` with every query logged in `handoff/REVIEW.md`).
- **Tier 3 (`One-Way Door`; `~5-10m`):** Disposable detached worktree + 1-sentence human worst-case fear + cross-vendor CLI (`agy --model claude-opus-5-5-high`) emitting report strictly to stdout/`/tmp/` -> verify clean main checkout `git status --porcelain` -> remove detached worktree -> copy verdict to `handoff/REVIEW.md`.

### Stage 7 - Touchpoint 2, 1-Click Push, Wave-1-First Merge & Gardening
`@orchestrator` (`[@user]`) prints a 1-Screen Headline Report (diff stat, HEAD SHA, top finding fixed, live proof). Approving triggers push -> PR -> CI -> squash-merge -> `git pull --ff-only origin main` -> next slice `intent-grill`. Run `python3 scripts/mine-transcripts.py --limit 20` regularly and promote recurring patterns (`Count >= 2` in `handoff/GARDENING_QUEUE.md`) via `OPEN -> LINT_BLOCKED -> WEEDED`.

---

## 4. Curated 33-Skill Catalog (+ `grilling` & `comment-sicko`)

Managed centrally in [core/skills/manifest.json](../core/skills/manifest.json) (`17` auto-loaded authored `core/skills/`; `16` verbatim `pstack/` skills loaded on-demand via `read_file ~/.agents/skills/<name>/SKILL.md`):

- **`shared` (`11` `pstack` skills):** `how`, `why`, `tdd`, `correct`, `no-comments`, `unslop`, `create-verification-skill`, `reflect`, `reframe`, `sharpen`, `statechart`.
- **`l1` (`9` skills - `@orchestrator`):** `architect`, `blast-radius`, `interrogate`, `no-prose` (`pstack`) + `intent-grill`, `product-discovery`, `strategy-offer`, `fde-deploy`, `gtm-growth-loop` (`core/skills/l1/`).
- **`swe` (`4` skills - `@swe`):** `taste-frontend`, `impeccable-product`, `motion-craft`, `browser-verify-cli`.
- **`harness` (`5` skills - `@harness`):** `harness-eval-boundary`, `eval-hillclimb`, `memory-reliability`, `mcp-builder`, `skill-creator`.
- **`ds` (`4` skills - `@ds`):** `benchmark-checklist` (`pstack`) + `ds-repro-guard`, `ds-experiment-loop`, `marimo-reactive`.
- **Host extras:** `grilling` (preserved manual interactive grill) and `comment-sicko` (`~/.gemini/config/agents/comment-sicko.md`).

---

## 5. Steering Cheatsheet & Lauren Tan V5 Inverse Pyramid

| Failure Symptom | Principle Violated | Fast Steering Command |
|---|---|---|
| Agent codes before validating pain or research | **Validate-First / 5-Part Filter** | `"Stop. Run Dunning-Kruger critique + live competitor research first. Zero files yet."` |
| Agent agrees sycophantically with weak spec | **Reality-Translator Contract** | `"Act as a Reality-Translator. Attack the weakest premise and cite real constraints."` |
| Same bug patched twice on same assumption | **Attack the Premise** | `"2 failed fixes on one premise. Stop patching, state the premise, test it directly."` |
| Purple/Inter slop or missing empty/error/Undo | **Evidence Over Surface Polish** | `"Re-read DESIGN.md. Fix OKLCH tokens and break-test empty/error/offline/Undo in agent-browser."` |
| Agent adds `# type: ignore`, `# noqa`, or `skip` | **Inverse Pyramid / Anti-Cheating** | `"No suppressions or skips. Fix root cause until verify-hygiene.sh PASS."` |
| Scaling/imputing before train/test split | **Split-First Zero Leakage** | `"Apply ds-repro-guard: seeded split first and pass tests/test_leakage_guard.py."` |

**Inverse Pyramid Priority:** Architecture & Codebase (largest) -> Static & Automated Checks -> 4-Layer Live Verification -> Prose (smallest).

---

## 6. `DESIGN.md`, `agy` Mapping, `90%` Hardware Guard & Hermes Gate

- **`DESIGN.md` (`<= 120` lines):** Pick 1 of 5 Genres (`quiet`, `character`, `atmosphere`, `data`, `loud`), calibrate 3 Taste Dials (`DESIGN_VARIANCE`, `MOTION_INTENSITY`, `VISUAL_DENSITY`), enforce OKLCH WCAG AA `>= 4.5:1`, semantic `<main>`/`<button>`, `loading`/`empty`/`error`/offline/Undo states, and never load `taste-frontend` + `impeccable-product` simultaneously.
- **`agy` & MCPs:** Map Cursor idioms via [pstack/docs/harness/antigravity.md](../pstack/docs/harness/antigravity.md); `invoke_subagent` accepts only `inherit`, `flash_lite`, `flash`, `pro`; active MCPs stay `<= 25` (`second-brain` `9` + `graphify` `12` = `21`).
- **`90%` Hardware Guard (`scripts/resource-guard.sh`):** `< 80%` RAM & `< 60%` swap (`GREEN`, capacity `2`), `80-89%` RAM (`WARN`, throttle `1`), `>= 90%` RAM or `>= 60%` swap (`BLOCKED`, exit `3`).
- **Hermes `v1.0.2+` Graduation (Post-`2027-01-09`):** Stays gated in [adapters/hermes/](../adapters/hermes/) (`cp -a` skills + `GLOBAL_AGENTS.md` + `PRINCIPLES.md` + `SOUL.md` + `6144 MB` Docker) until all 6 checks in [MIGRATION_CHECKLIST.md](../adapters/hermes/MIGRATION_CHECKLIST.md) pass. Never proxy `agy` OAuth tokens into Hermes.

---

## 7. Honest Residual Gaps, ToC Summary & Anti-Critique QnAs

### 7.1 Residual Gaps & Theory of Constraints Summary (Canonical Details: [WORKFLOW_STANDARD.md §3.1-§3.6](WORKFLOW_STANDARD.md#3-enforcement-reality-accepted-trade-offs--evolution-path-alternatif---opsi-3))

| # | Residual Gap | Root Cause | Mitigation & Graduation Trigger |
|---|---|---|---|
| 1 | **Non-Enforced Handoff/Review Schemas** | `branch-handoff.schema.json` & `review.schema.json` are advisory checklists; shared UID workspace; no auto-scaffolded target CI. | Rely on hard gates (cgroup, `workspace:` mutex, Git hooks -> `verify-hygiene.sh`) + Touchpoint 2 smoke; log `[HANDOFF_FRICTION]` to graduate to Opsi 3. |
| 2 | **No Native Internal Sender-ACL Hook** | OpenBot `0.92.0` `projection_messaging_allowed_senders` covers external connectors only. | `leadAgentId = @orchestrator` + `CHANNEL_INSTRUCTIONS.md` + L2 1-line refusal guard (soft-enforced; labeled honestly). |
| 3 | **Same-Family Bias & Tier 2 Courier Tax** | L1 & L2 share Gemini family; GUI Thread B costs `+2` switches per `NEEDS_FIX` (`~32-51m` hybrid Wave 1+2 cost, `55-73%` Wave 2 RAM). | Obey deterministic `audit_tier` in `verify-hygiene.sh --base`; use **headless `agy -p` (`0` GUI switches)** for Tier 2 and cross-vendor CLI detached worktree for Tier 3. |
| 4 | **Elevated `agent-roles.json` Debt (`36 > 32`)** | `profile=all` loads `36` skills/bot vs OpenBot `INPUT_LIMITS.agentSkills = 32`. | Map 4 UUIDs in `agent-roles.json` (`18-23 <= 32`) on first `[SKILL_SCOPE_DRIFT]` or next GUI setup touchpoint. |
| 5 | **GUI `openbot.db` Prompt Drift** | `openbot.db` is GUI-owned SQLite (never mutated by CLI). | Re-paste `core/prompts/*.md` and `CHANNEL_INSTRUCTIONS.md` into OpenBot GUI whenever changed. |
| 6 | **Self-Reporting Trigger Blindness** | Manual `4`-tag logging in `GARDENING_QUEUE.md` (`[HANDOFF_FRICTION]`, `[AUDIT_FRICTION]`, `[SERIAL_BOTTLENECK]`, `[SKILL_SCOPE_DRIFT]`). | Supplement with `python3 scripts/mine-transcripts.py --limit 20` before `/reflect` or `/correct`. |
| 7 | **Hermes Post-`2027-01-09` OAuth Uncertainty** | Unpaid pilot terms & local `v0.23.6` binary. | Stay 100% on `adapters/agy-openbot/` behind safety gate. |
| 8 | **Harness Meta-Work Trap** | Polishing rules instead of shipping real product value. | Freeze `agent-stack` when `smoke-test-benchmark.sh` = `100/100` unless real friction fires a trigger. |

### 7.2 High-Signal Anti-Critique QnAs

- **Q1: Why not run `init-workspace.sh` before critique so `BRIEF.md` exists immediately?**
  **A:** Because killed ideas would pollute directories with `.git`, hooks, and stub files. Validate-First runs critique + live research with `0` files on disk, and invokes `init-workspace.sh --init-git` ONLY after `yes`.
- **Q2: Why does plain-text `@swe` on line 1 not trigger `@swe` in OpenBot?**
  **A:** Code audit of OpenBot `0.92.0` (`channel-service.ts`) proved leading `@mention` parsing runs only on human sends; bot-to-bot dispatch requires `channel_assign(..., resources: ["workspace:<abs-dir>"])`, which also engages OpenBot's native workspace mutex. Line-1 `[@swe]` remains a clean human visibility tag.
- **Q3: Can I skip `intent-grill` for a 15-minute bug fix?**
  **A:** Yes. Use Mode A (Direct `agy`), prove the fix on the live artifact, pass `verify-hygiene.sh`, and add 1 line to `docs/FEATURE_MAP.md` only if a boundary/contract changed.
- **Q4: How do I update vendored `pstack/` upstream cleanly?**
  **A:** Because `pstack/` has `0` local edits, clone `backnotprop/pstack` to `/tmp`, `rsync --delete` into `pstack/`, re-run `scripts/install.sh` and `scripts/smoke-test-benchmark.sh`.
