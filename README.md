<div align="center">

<img src="docs/assets/fig01-hero.svg" alt="agent-stack v3.1.1 hero: USER to @orchestrator L1 100% Neon, yes gate through resource-guard to @swe 45%, @harness 35%, @ds 20%, PASS/NEEDS_FIX review loop, blue 1-click push, BRIEF DESIGN ROADMAP paper stack" width="100%">

# agent-stack

**Empirically benchmarked Hybrid Physical 2-Layer AI engineering & product-building stack: 4-bot Dual-Tier Gemini orchestration (`@orchestrator` on `gemini-4-neon-xhigh` + `@swe`/`@harness`/`@ds` on `gemini-pro-orchestrator` / `Orchestrator (Carbon)`), `33` curated SkillsBench-compliant skills, persistent `DESIGN.md` ultra-taste UI/motion craft, deterministic eval/leakage gates, `90%` hardware guard, and zero-rewrite portability from `agy`/OpenBot to Hermes Agent `v1.0.2+`.**

[![CI](https://github.com/npcmaul/agent-stack/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)
[![Topology: 4-Bot Dual-Tier Gemini](https://img.shields.io/badge/Topology-4--Bot%20Dual--Tier%20Gemini%20(Neon%20XHigh%20%2B%20Carbon)-0A66C2.svg)](ARCHITECTURE.md)
[![Skills: 33 Curated](https://img.shields.io/badge/Skills-33%20Curated%20(-74.4%25%20Bloat)-2E8555.svg)](core/skills/manifest.json)
[![Runtime: 100% agy + Hermes Ready](https://img.shields.io/badge/Runtime-100%25%20agy%20%2B%20Hermes%20v1.0.2%2B-4F46E5.svg)](adapters/hermes/MIGRATION_CHECKLIST.md)
[![Smoke Benchmark: 100/100](https://img.shields.io/badge/Smoke%20Benchmark-100%2F100%20PASS-brightgreen.svg)](scripts/smoke-test-benchmark.sh)
[![Guidebook: v3.1.1 Manual](https://img.shields.io/badge/Guidebook-v3.1.1%20Full%20Manual-F59E0B.svg)](docs/GUIDEBOOK.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](pstack/LICENSE)

[Purpose](#1-system-purpose-and-scope) · [Architecture](#2-hybrid-physical-2-layer-architecture) · [Workflow](#3-end-to-end-execution-workflow) · [Structure](#4-repository-structure) · [Validation](#5-empirical-validation-and-benchmark-scoreboard) · [Quickstart](#6-quickstart) · [Guidebook](docs/GUIDEBOOK.md) · [Docs](#7-documentation-reading-order) · [References](#8-references-and-provenance)

</div>

This repository implements an end-to-end AI Solution Architect, Forward Deployment Engineer (FDE), AI Engineer, and Product Builder operating stack for Omarchy Linux (`x86_64`, `15 GiB` RAM, `16` threads, RTX 2050 `4 GB` VRAM, strict zero-billing first).
It unifies a 100% harness-agnostic `core/` across Host `agy`, OpenBot Sandbox (`adapters/agy-openbot/`), and future Hermes Agent `v1.0.2+` profiles (`adapters/hermes/`), backed by isolated local empirical benchmarks, GitHub Actions CI, `6`-check hygiene hooks, transcript mining, and anti-bias eval sandboxes.

---

## 1. System Purpose and Scope

### 1.1 Engineering Problems Addressed

1. **Nested Orchestration Token & Latency Tax:** Blindly stacking `L1 -> L2 Sub-Orchestrator -> L3 Workers` looks tidy on paper but burned `3.82x` total tokens (`2.69M` vs `704k`), `4.17x` turns (`50` vs `12`), and ran `68.4%` slower (`617s` vs `367s`) at identical `12/12` pass rates in local `agy` benchmarks. `agent-stack` v3.1 runs Layer 2 branches **directly in one continuous context** by default (`1-hop`) and allows `<= 2` disjoint subagents ONLY for `> 400` LoC splits, breadth-first sweeps, or parallel evals when RAM `< 80%`.
2. **Global Context Bloat & Skill Overlap:** Loading `129` global skills plus always-on vendor plugins (`vercel-plugin` `296` tools + `data-agent-kit-plugin` `148` tools) imposed a `22.7k-23.5k` Turn-1 cold token tax on every spawned subagent. `core/skills/manifest.json` subtracts `74.4%` of bloat down to **33 compact skills (`<= 180` lines)**, while `scripts/install.sh --isolate-host-plugins` moves bloated vendor plugins to opt-in `~/.gemini/config/plugins-disabled/`.
3. **AI-Slop UI, Unverified Harnesses & Leaky ML Pipelines:** Generic agent prompts ship purple/Inter UI slop missing `empty`/`error`/`Undo` states, burn LLM calls on deterministic rules, echo stale memory across layers, and leak test-set statistics into training preprocessing. `agent-stack` v3.1 enforces root `DESIGN.md` + phase-gated `taste-frontend` / `impeccable-product` -> `motion-craft` -> `browser-verify-cli`, `Promptfoo` + `Inspect AI` + SHA-256 anti-echo memory, and split-first `ds-repro-guard` with 2x bit-identical SHA-256 and counterfactual leakage tests.
4. **Soft-Rule Drift & Hardware OOM Crashes:** Prose-only guidelines decay and uncapped parallel sessions freeze a `15 GiB` Omarchy workstation. Enforcement lives in executable gates (`verify-hygiene.sh`, Git `pre-commit` / `pre-push` hooks, `scripts/resource-guard.sh` `80%` warn / `90%` throttle, `MemoryHigh=9G` / `MemoryMax=11G` cgroup limits, and GitHub Actions CI).
5. **Harness Lock-In Between `agy`/OpenBot and Hermes Agent:** Tightly coupling rules and skills to one GUI runtime forces full rewrites during runtime transitions. Separating harness-agnostic `core/` from thin `adapters/agy-openbot/` and `adapters/hermes/` enables zero-rewrite portability once Hermes OAuth graduates post-`2027-01-09`.

<img src="docs/assets/fig02-five-problems.svg" alt="Five engineering problems measured: nested orchestration 3.82x token tax, 129 skills bloat, AI-slop output, 15 GiB OOM risk, harness lock-in" width="100%">

### 1.2 System Boundaries

- **Inside System Boundary:** Harness-agnostic `core/` (`PRINCIPLES.md`, 4 `<= 2000`-char prompts, `33`-skill `manifest.json`, `DESIGN_TEMPLATE.md`, `BRIEF`/`ROADMAP`/`FEATURE_MAP`/`GARDENING` contracts, `branch-handoff.schema.json` & `review.schema.json`, and `ts-react`/`python-harness`/`python-ds` starters), static `config/GLOBAL_AGENTS.md` (`<= 60` lines), unmodified upstream `pstack/` (`60` skills + `antigravity.md` + `comment-sicko.md`), active `adapters/agy-openbot/` installer/roster/cgroup launcher, graduation-gated `adapters/hermes/` 4-profile prototype, comprehensive operational guidebook ([docs/GUIDEBOOK.md](docs/GUIDEBOOK.md)), `scripts/resource-guard.sh`, `scripts/init-workspace.sh`, `scripts/verify-hygiene.sh`, `scripts/mine-transcripts.py`, `scripts/eval-sandbox.sh`, `scripts/smoke-test-benchmark.sh`, and `.github/workflows/ci.yml`.
- **Outside System Boundary:** OpenBot Desktop GUI internal SQLite database (`openbot.db`), personal `second-brain` vault notes, `graphify` repository indexes, host Omarchy system files (`/usr/share/omarchy`, `/etc/*`, `/boot`), `.env` secrets/API keys/PATs, and live Hermes OAuth graduation before `2027-01-09`.

<img src="docs/assets/fig03-system-boundaries.svg" alt="System boundaries: rigid wall around core/, pstack/, agy adapter ACTIVE, hermes adapter GATED, scripts and CI; MCP gate for browser, second-brain and graphify; blocked host, vault secrets and OAuth key" width="100%">

---

## 2. Hybrid Physical 2-Layer Architecture

<img src="docs/assets/fig04-2layer-topology.svg" alt="2-layer topology: USER sole contact to @orchestrator L1 100% Neon platform, dispatch bus to @swe 45% output website, @harness 35% output eval proof, @ds 20% output analysis, core/ foundation slab" width="100%">

### 2.1 Four-Bot Dual-Tier Gemini Topology (`User <-> L1 -> L2`)

| Bot Handle | Layer | Priority | `agy` Model Slug | Display Name | Scoped Skills | Owned Artifacts & Deterministic Gates |
|---|---|---|---|---|---|---|
| **`@orchestrator`** | L1 (Sole User Contact) | `100%` | `gemini-4-neon-xhigh` | `Gemini Neon (XHigh)` | `9` L1 + `11` shared (`20`) | Discovery, strategy, FDE deploy, `intent-grill`, `BRIEF.md`, `DESIGN.md`, `ROADMAP.md`, L2-Isolated Verification-First Review (`handoff/REVIEW.md`), `second-brain` & `graphify` MCP |
| **`@swe`** | L2 Autonomous Branch | `45%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` alt) | `Orchestrator (Carbon)` | `4` SWE + `11` shared (`15`) | `DESIGN.md`, phase-gated `taste-frontend` OR `impeccable-product`, `motion-craft`, `browser-verify-cli` (`agent-browser`), `tsc`, strict `eslint.boundaries` |
| **`@harness`** | L2 Autonomous Branch | `35%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` alt) | `Orchestrator (Carbon)` | `5` Harness + `11` shared (`16`) | `harness-eval-boundary`, `memory-reliability` (SHA-256 anti-echo), `eval-hillclimb` (`Promptfoo` + `Inspect AI`), `mcp-builder` (`< 25` tools), `skill-creator` |
| **`@ds`** | L2 Autonomous Branch | `20%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` alt) | `Orchestrator (Carbon)` | `4` DS + `11` shared (`15`) | `uv` + DuckDB/Polars + `marimo` + MLflow, `ds-experiment-loop` (DS-STAR + AIDE), `ds-repro-guard` (2x SHA-256 + counterfactual leakage test), `benchmark-checklist` |

<img src="docs/assets/fig05-four-bot-roster.svg" alt="Four-bot roster at work: @orchestrator grills ideas 20 skills Neon, @swe builds website 15 skills Carbon, @harness builds and evaluates agents 16 skills Carbon, @ds tinkers data graph 15 skills Carbon, 11 shared skills" width="100%">

### 2.2 Portable Core vs. Thin Runtime Adapters

- **Portable Core (`core/`):** 100% runtime-agnostic rules, prompts, `33`-skill manifest, JSON schemas, templates, and language stack starters (`ts-react`, `python-harness`, `python-ds`).
- **Active Adapter (`adapters/agy-openbot/`):** Symmetrically symlinks `GLOBAL_AGENTS.md`, `PRINCIPLES.md`, `comment-sicko.md`, and the `33` curated skills across Host, OpenBot Sandbox, and every `OpenBot/Agents/agent-*` directory (with optional per-bot `agent-roles.json` scoping), isolates bloated global plugins (`--isolate-host-plugins`), and enforces `MemoryHigh=9G` / `MemoryMax=11G` via `systemd-run`.
- **Future Adapter (`adapters/hermes/`):** Pre-built 4-profile `config.prototype.yaml` (`6144 MB` / `4` CPU Docker, `cp -a` non-symlink skills, `dashboard.sessions: gateway`, `prompt_caching.cache_ttl: auto`) intentionally gated from live installation until all 6 checks in [adapters/hermes/MIGRATION_CHECKLIST.md](adapters/hermes/MIGRATION_CHECKLIST.md) pass post-`2027-01-09`.

<img src="docs/assets/fig06-core-adapters.svg" alt="Portable core strata rules, 33-skill manifest, schemas, templates, starters; docked to agy OpenBot ACTIVE MemoryMax 11G, waiting gated Hermes post-2027-01-09" width="100%">

<img src="docs/assets/fig07-skill-manifest.svg" alt="33-skill manifest: 33 of 129 kept, -74.4% bloat removed, skills colored by owner 9/4/5/4 plus 11 shared purple, scoped totals 20/15/16/15" width="100%">

---

## 3. End-to-End Execution Workflow

<img src="docs/assets/fig08-validate-first.svg" alt="Validate-First: Reality-Translator critique and research, intent-grill 2-4 options zero strawmen with grill-again loop, yes/kill diamond, kill leaves 0 junk files, yes locks BRIEF DESIGN ROADMAP and scaffolds, Touchpoint 1 of 2" width="100%">

1. **Validate-First Critique, Live Research & `intent-grill` (Touchpoint 1, `@orchestrator`, Zero-Terminal):** Inside one OpenBot project channel bound to an empty directory, pitch a raw idea with zero workflow commands (100% English-only). `@orchestrator` (Reality-Translator) automatically runs Dunning-Kruger critique + live external/technical research (`0` files created), then runs 1 adaptive `intent-grill` round (`2-4` zero-strawman options). Killed ideas leave `0` junk files; replying `yes` auto-detects the stack, runs `scripts/init-workspace.sh <dir> --stack <stack> --init-git`, and locks `handoff/BRIEF.md`, `DESIGN.md`, and `docs/ROADMAP.md`.
2. **Hardware-Guarded Single-Channel Routing (`scripts/resource-guard.sh` + `CHANNEL_INSTRUCTIONS.md`):** Defaults to **sequential single-L2 execution (`1` bot per turn) + Wave-1-First Merge** (merge verified Wave 1 to `main` before Wave 2 starts), using line-1 visibility tags (`[@user]`/`[@swe]`/`[@harness]`/`[@ds]`) paired with OpenBot `0.92.0` `channel_assign(..., resources: ["workspace:<abs-dir>"])` hard workspace locking; manual parallel execution (`<= 2` disjoint slices) requires separate `git worktree` checkouts when RAM `< 80%` (see [WORKFLOW_STANDARD.md §3.4](docs/WORKFLOW_STANDARD.md#34-concurrency-policy-default-sequential--wave-1-first-merge-manual-worktree-exception-suspension--graduation)).

<img src="docs/assets/fig09-routing-execution.svg" alt="Routing and execution resource guard gauge: under 80% GREEN 2 jobs parallel conditionally, 80-89% WARN 1 job sequential Pola A, 90%+ BLOCKED dispatch refused, slice at most 400 LoC, Wave 1 merges before Wave 2" width="100%">
3. **Direct Single-Context Branch Execution (`@swe` / `@harness` / `@ds` on `gemini-pro-orchestrator`):** Executes `<= 400` net logic LoC on `feat/<slice>` with phase-gated skills, live artifact proof, `comment-sicko`, and `verify-hygiene.sh --base origin/main` (enforced by Git hooks), returning an Evidence Bundle guided by the non-enforced `branch-handoff.schema.json` checklist.
4. **L2-Isolated Verification-First Review (`@orchestrator` on `gemini-4-neon-xhigh`, Escalated by Risk):** Inspects Verification Artifacts first (`verify-hygiene.sh`, `graphify get_pr_impact`, live runtime proof), writes `PASS` or `NEEDS_FIX` (`MAX_RETRIES=3`), audit mode & model, and every Tier 2/3 `graphify` query to `handoff/REVIEW.md` guided by the non-enforced `review.schema.json` checklist, updates `ROADMAP.md` & `FEATURE_MAP.md`, and persists durable lessons to `second-brain`. Slices `> 200` LoC / architecture / security-adjacent escalate to a new-thread fresh-context pointer audit (`~2-3m` human budget, fixed per-stack mandatory gates, additive-only; [FALSIFICATION_BRIEF_TEMPLATE.md](core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md)); `One-Way Door` slices add cross-vendor CLI read-only audit (`~5-10m` + 1-sentence human worst-case fear; [WORKFLOW_STANDARD.md §3.5](docs/WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)).

<img src="docs/assets/fig10-risk-tiered-audit.svg" alt="Risk-tiered audit: feat slice diff at most 400 LoC, audit_tier telemetry over 200 LoC or risk paths, Tier 1 30-60s, Tier 2 2-3m fresh-context, Tier 3 5-10m one-way door, REVIEW.md PASS or NEEDS_FIX loop max 3, 1-click push" width="100%">
5. **1-Screen Headline Report & 1-Click Push (Touchpoint 2: `30-60s` Tier 1 | `~2-3m` Tier 2 | `~5-10m` Tier 3):** Presents diff summary, top finding caught & fixed, and live proof; approval triggers push, PR create, CI check, squash-merge, `main` pull, and auto next-slice `intent-grill`. See [docs/WORKFLOW_STANDARD.md](docs/WORKFLOW_STANDARD.md#3-enforcement-reality-accepted-trade-offs--evolution-path-alternatif---opsi-3) for hard-enforced vs. advisory gates, deferred `agent-roles.json` soft-enforcement debt, and the trigger-driven path to Opsi 3.

---

## 4. Repository Structure

```text
agent-stack/
├── .github/workflows/ci.yml          # Syntax, hygiene, schema, prompt/skill caps, isolated 100-pt smoke benchmark
├── AGENTS.md                         # Repo-local contributor and agent contract
├── ARCHITECTURE.md                   # Layered architecture, component contracts, and control flow
├── CHANGELOG.md                      # Version history (v1.0.0 -> v3.1.1)
├── README.md                         # System overview, scoreboard, quickstart, reading order, provenance
├── config/
│   ├── GLOBAL_AGENTS.md              # Static append-only global prefix (34 lines, <= 60 budget)
│   └── pstack-models.md              # Valid Antigravity invoke_subagent tiers (no raw vendor slugs)
├── core/                             # 100% HARNESS-AGNOSTIC PORTABLE CORE
│   ├── rules/PRINCIPLES.md           # Distilled 24 Lauren Tan + actionable product/design/memory principles
│   ├── prompts/                      # orchestrator.md, swe.md, harness.md, ds.md (all <= 2000 chars YAML)
│   ├── skills/                       # manifest.json (33 curated skills: l1/, swe/, harness/, ds/, shared)
│   ├── contracts/                    # DESIGN_TEMPLATE.md, FALSIFICATION_BRIEF, BRIEF, ROADMAP, FEATURE_MAP, GARDENING, checklists
│   └── stacks/                       # ts-react/, python-harness/ (Promptfoo), python-ds/ (leakage guard)
├── adapters/
│   ├── agy-openbot/                  # ACTIVE: 4-bot bots.json, CHANNEL_INSTRUCTIONS.md, openbot-sandbox (9G/11G), install.sh
│   └── hermes/                       # POST-2027-01-09: 4 profiles (6 GiB Docker), install.sh, MIGRATION_CHECKLIST.md
├── openbot/                          # Backward-compatible shims mirroring bots.json and openbot-sandbox
├── pstack/                           # Verbatim unmodified upstream backnotprop/pstack (60 skills, 0 local edits)
├── vendor/UPSTREAM_SOURCES.md        # MIT provenance, adoption evidence, and companion CLI setup
├── docs/
│   ├── assets/                       # v3.1.1 Visual Explainer SVGs (fig01-fig10 Batch 1, benchmark scoreboard)
│   ├── GUIDEBOOK.md                  # Complete English-only v3.1.1 operational guidebook, 33-skill catalog & QnAs
│   ├── WORKFLOW_STANDARD.md          # Canonical Hybrid Physical 2-Layer workflow standard
│   ├── HUMAN_MERGE_GATE.md           # Solo Evidence 2-Touchpoint loop and Team/Production upgrade path
│   ├── OPENBOT_SETUP.md              # OpenBot Desktop GUI vs CLI boundary and 4-bot wiring guide
│   └── PERSONAL_PREFERENCES.md       # Permanent writing, epistemic, Git, and GitHub doc standards
└── scripts/
    ├── install.sh                    # Delegates to adapters/agy-openbot/install.sh (--dry-run, --isolate-host-plugins)
    ├── init-workspace.sh             # Scaffolds DESIGN.md, contracts, stack starters, pre-commit & pre-push hooks
    ├── resource-guard.sh             # Live 80% warn / 90% block hardware guard (--json, --check-spawn)
    ├── verify-hygiene.sh             # 6-check deterministic hygiene & anti-cheating gate (--json, --base)
    ├── smoke-test-benchmark.sh       # 25-check / 100-point E2E verification suite
    ├── eval-sandbox.sh               # Anti-bias neutrally named /tmp/work-task-* sandbox creator
    └── mine-transcripts.py           # Read-only secret-redacting Antigravity transcript failure miner
```

---

## 5. Empirical Validation and Benchmark Scoreboard

<img src="docs/assets/benchmark-scoreboard.svg" alt="Empirical validation and benchmark scoreboard: 5 suites totaling 100/100 verified, 6/6 hygiene gate pass, 1-hop vs 2-hop 3.82x token reduction, compact skills +25 pp accuracy lift, -22.7k Turn-1 plugin isolation" width="100%">

### 5.1 Isolated Local `agy` A/B Benchmarks

| Local Experiment | Measured Result | Architectural Consequence in v3.1 |
|---|---|---|
| **1-Hop Direct (`run-flat`) vs. 2-Hop Nested (`run-nested`)** | Identical `12/12` pass rate, but nesting burned **`3.82x` total tokens** (`2.69M` vs `704k`), **`4.17x` turns** (`50` vs `12`), ran **`68.4%` slower** (`617s` vs `367s`), and paid `23,991` cold Stage-2 cache-miss tokens. | Layer 2 branches (`@swe`, `@harness`, `@ds`) execute **directly in one continuous context** by default (`<= 2` disjoint subagents ONLY on `> 400` LoC splits/sweeps/evals when RAM `< 80%`). |
| **Compact Skills (`skill-guided`) vs. Vanilla (`skill-vanilla`) on `flash`** | 3 compact domain skills (`~900` tok) lifted behavioral pass rate from **`9/12` (`75%`, purple/Inter slop + `# noqa`)** to **`12/12` (`100%`, `+25 pp`, `0` suppressions)** while running **`3.4%` faster** and using **`9.2%` fewer tokens** (`573k` vs `631k`). | Replaced `129` bloated skills with **`33` compact (`<= 180` lines) curated skills** (`-74.4%` subtraction), scoped `15-20` per bot with `<= 2-3` loaded per phase. |
| **Host Turn-1 Context Audit (`transcript.jsonl`)** | Every `agy` subagent paid **`22.7k-23.5k` cold Turn-1 tokens** from always-on `vercel-plugin` (`40` skills / `296` MCP tools) + `data-agent-kit-plugin` (`22` skills / `148` MCP tools). | `scripts/install.sh --isolate-host-plugins` isolates bloated vendor plugins to `~/.gemini/config/plugins-disabled/`, keeping lean `second-brain` (`9` tools) + `graphify` (`12` tools). |

### 5.2 Reproducible 100-Point Smoke Benchmark & Hygiene Scoreboard

| Suite | Verified Assertions | Score | Status |
|---|---|---|---|
| **1. Unified Core, 33-Skill Manifest, Contracts & CI** | `33` unique skills (`<= 180` lines authored), unmodified `pstack/` (`60` skills + `antigravity.md` + `comment-sicko.md`), JSON schemas, `DESIGN_TEMPLATE.md` frontmatter, CI + `PRINCIPLES.md` + `UPSTREAM_SOURCES.md` | `20 / 20` | **PASS** |
| **2. Host & OpenBot Sandbox Symmetry** | `GLOBAL_AGENTS.md` (`<= 60` lines) & `PRINCIPLES.md` linked identically on Host & Sandbox, stale `~/AGENTS.md` absent, non-Nix `skills.json`, global `comment-sicko`, exact `33` curated + `grilling` (`34` total, zero pruned/legacy overlaps) | `24 / 24` | **PASS** |
| **3. 4-Bot Dual-Tier Gemini Roster, Prompts & Hermes Adapter** | Valid 4-bot `bots.json` (`@orchestrator` `gemini-4-neon-xhigh` + 3x L2 `gemini-pro-orchestrator`, `80%`/`90%` guard), 4 YAML prompts `<= 2000` chars, per-agent OpenBot dirs synced cleanly, valid `pstack-models.md`, Hermes 4-profile YAML + `--dry-run` + ungraduated live gate block | `20 / 20` | **PASS** |
| **4. E2E CLI Contracts, 90% Guard, Stack Starters & Git Hooks** | `--help`/`--dry-run` zero side effects; `resource-guard.sh` GREEN (`60%` -> `2`), WARN (`85%` -> `1`), BLOCKED (`92%` -> exit `3`); `init-workspace.sh --stack hybrid` & `python-ds`; `verify-hygiene.sh --json` `6`-check PASS; managed `pre-commit` & `pre-push` negative tests block skips, suppressions, direct `main` & rogue pushes | `28 / 28` | **PASS** |
| **5. Transcript Mining & Anti-Bias Eval Sandbox** | `mine-transcripts.py` detects failure/correction signals & redacts secrets; `eval-sandbox.sh` creates neutral `/tmp/work-task-*` Git sandbox free of `eval`/`test`/`grade` tokens | `8 / 8` | **PASS** |
| **Total Smoke Benchmark** | `bash scripts/smoke-test-benchmark.sh` (`25` checks, verified on Host + isolated CI `ubuntu-latest`) | **`100 / 100 (100%)`** | **VERIFIED** |
| **Repository Hygiene Gate** | `bash scripts/verify-hygiene.sh --base main .` (whitespace, sensitive files, anti-cheat diff, lint/type suppressions, secrets, path leaks/em dashes/skill caps) | **`6 / 6`** | **PASS** |

---

## 6. Quickstart

```bash
# 1. Sync Host + OpenBot Sandbox (33 curated skills, GLOBAL_AGENTS, PRINCIPLES, comment-sicko) and isolate bloated global plugins
bash scripts/install.sh --isolate-host-plugins

# 2. Verify full 25-check / 100-point smoke benchmark and 6-check repository hygiene gate
bash scripts/smoke-test-benchmark.sh
bash scripts/verify-hygiene.sh .

# 3. Check live workstation utilization against the 80% warn / 90% throttle hardware guard
bash scripts/resource-guard.sh --json

# 4. Scaffold a new project workspace (ts-react | python-harness | python-ds | hybrid) with DESIGN.md and Git hooks
bash scripts/init-workspace.sh ~/Work/openbot-sandbox/workspaces/<project-name> --stack hybrid

# 5. Mine recent Antigravity transcripts for recurring failure modes before /reflect or /correct
python3 scripts/mine-transcripts.py --limit 20

# 6. Create an anti-bias neutrally named sandbox before A/B testing a skill or prompt edit
bash scripts/eval-sandbox.sh

# 7. Preview future Hermes Agent v1.0.2+ profile provisioning (gated until post-2027-01-09 graduation)
bash adapters/hermes/install.sh --dry-run
```

---

## 7. Documentation Reading Order

1. [README.md](README.md) - System purpose, architecture summary, empirical scoreboard, quickstart, and provenance.
2. [ARCHITECTURE.md](ARCHITECTURE.md) - Architectural principles, layer decomposition, executable component contracts, and control flow.
3. [docs/GUIDEBOOK.md](docs/GUIDEBOOK.md) - Complete English-only v3.1.1 operational guidebook: empirical rationale, zero-terminal single-channel journey, 33-skill catalog, `DESIGN.md` craft, OpenBot `0.92.0` capability matrix, residual gaps, and anti-critique QnAs.
4. [docs/WORKFLOW_STANDARD.md](docs/WORKFLOW_STANDARD.md) - Canonical Hybrid Physical 2-Layer workflow across Discovery, SWE, Harness, and DS.
5. [docs/HUMAN_MERGE_GATE.md](docs/HUMAN_MERGE_GATE.md) - Solo Evidence 2-Touchpoint loop (`intent-grill` -> 1-Screen Report + 1-Click Push) and Team/Production upgrade path.
6. [docs/OPENBOT_SETUP.md](docs/OPENBOT_SETUP.md) - OpenBot GUI vs CLI boundary, 4-bot Dual-Tier Gemini setup, and `agent-roles.json` scoping.
7. [adapters/hermes/MIGRATION_CHECKLIST.md](adapters/hermes/MIGRATION_CHECKLIST.md) & [adapters/hermes/PROVIDER_AUTH_MATRIX.md](adapters/hermes/PROVIDER_AUTH_MATRIX.md) - Post-`2027-01-09` Hermes Agent `v1.0.2+` graduation gates and provider compliance rules.
8. [vendor/UPSTREAM_SOURCES.md](vendor/UPSTREAM_SOURCES.md) - Upstream MIT provenance, adoption benchmarks, and companion CLI commands.
9. [docs/PERSONAL_PREFERENCES.md](docs/PERSONAL_PREFERENCES.md) - Permanent writing, epistemic, commit, GitHub documentation, and Omarchy host standards.
10. [pstack/docs/harness/antigravity.md](pstack/docs/harness/antigravity.md) - Upstream Antigravity (`agy`) harness mapping for `pstack`.
11. [CHANGELOG.md](CHANGELOG.md) - Full release history (`v1.0.0` -> `v3.1.1`).

---

## 8. References and Provenance

| Component | Upstream Source | Provenance & Role in v3.1 | License |
|---|---|---|---|
| **pstack Methodology & Core Skills** | [backnotprop/pstack](https://github.com/backnotprop/pstack) (mirror of Lauren Tan's [cursor/plugins/pstack](https://github.com/cursor/plugins/tree/main/pstack)) | Vendored verbatim under `pstack/` (`0` edits); `16` highest-ROI skills activated via `manifest.json` + `comment-sicko.md` | MIT |
| **Gallery-Grade UI & Taste Dials** | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | Distilled into compact `core/skills/swe/taste-frontend/` (landing, marketing, hero surfaces) | MIT |
| **Product-App UI, OKLCH & Polish** | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Distilled into compact `core/skills/swe/impeccable-product/` (complex apps, dashboards, state clarity) | MIT |
| **Web Physics Motion Craft** | [emilkowalski/skills](https://github.com/emilkowalski/skills) | Distilled into on-demand `core/skills/swe/motion-craft/` (`motion`, springs, `prefers-reduced-motion`) | MIT |
| **Token-Lean Browser CLI Verification** | [vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser) | Distilled into `core/skills/swe/browser-verify-cli/` (`82-93%` cheaper than `playwright-mcp`) | Apache-2.0 |
| **Reactive Notebooks & Local EDA** | [marimo-team/skills](https://github.com/marimo-team/skills) | Distilled into `core/skills/ds/marimo-reactive/` (`marimo`, DuckDB/Polars, `uv`) | Apache-2.0 |
| **MCP Server Design & Skill Authoring** | [anthropics/skills](https://github.com/anthropics/skills) | Distilled into `core/skills/harness/mcp-builder/` and `skill-creator/` (`<= 25` tools, `<= 180` lines) | MIT / Apache-2.0 |
| **Agent Evaluation & Red-Teaming** | [promptfoo/promptfoo](https://github.com/promptfoo/promptfoo) & [UKGovernmentBEIS/inspect_ai](https://github.com/UKGovernmentBEIS/inspect_ai) | Grounded in `core/skills/harness/eval-hillclimb/` and `core/stacks/python-harness/promptfoo.yaml` | MIT |
| **Future Portable Agent Runtime** | [NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent) | Pre-wired graduation adapter under `adapters/hermes/` (`v1.0.2+` Olympus, Docker sandbox) | MIT |
| **Agent Skills Specification** | [agentskills.io](https://agentskills.io) | Portable `SKILL.md` frontmatter and discovery standard | Open Standard |
