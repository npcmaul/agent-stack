<div align="center">

<img src="docs/assets/hero-five-layer-stack.svg" alt="agent-stack five-layer architecture: runtime and CI, global rules, skills agents and models, tools plugins and telemetry, project contract and hooks - synced by install.sh to Host and Sandbox, smoke benchmark 100/100" width="100%">

# agent-stack

**Single-track agentic engineering execution stack built on unmodified `backnotprop/pstack`, 100% Antigravity CLI (`agy`), hard hygiene enforcement, and 2-bot OpenBot cross-family orchestration.**

[![CI](https://github.com/npcmaul/agent-stack/actions/workflows/ci.yml/badge.svg)](https://github.com/npcmaul/agent-stack/actions/workflows/ci.yml)
[![Upstream: backnotprop/pstack](https://img.shields.io/badge/pstack-backnotprop%2Fpstack%20(60%20skills)-blue.svg)](pstack/README.md)
[![Runtime: Antigravity CLI](https://img.shields.io/badge/Runtime-100%25%20agy-0A66C2.svg)](pstack/docs/harness/antigravity.md)
[![OpenBot: 2-Bot Cross-Family](https://img.shields.io/badge/OpenBot-2--Bot%20(%40poteto%20%2B%20%40interrogator)-2E8555.svg)](docs/OPENBOT_SETUP.md)
[![Benchmark: 100% PASS](https://img.shields.io/badge/Smoke%20Benchmark-100%2F100%20PASS-brightgreen.svg)](scripts/smoke-test-benchmark.sh)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](pstack/LICENSE)

[Purpose](#1-system-purpose-and-scope) · [Architecture](#2-single-track-five-layer-architecture) · [Workflow](#3-end-to-end-execution-workflow) · [Structure](#4-repository-structure) · [Validation](#5-empirical-validation-and-benchmark-scoreboard) · [Quickstart](#6-quickstart) · [Docs](#7-documentation-reading-order) · [References](#8-references-and-provenance)

</div>

This repository implements a streamlined, single-track agentic engineering stack for Linux (`x86_64`, `15 GiB` RAM solo workstation ceiling, strict zero-billing first).
It synchronizes identical global rules, `60` unmodified `backnotprop/pstack` skills, personal `custom-skills/`, global `comment-sicko`, and Antigravity tier configs across both Host `agy` and OpenBot Sandbox, backed by GitHub Actions CI, Git `pre-commit` hygiene hooks, transcript mining, and anti-bias eval sandboxes.

---

## 1. System Purpose and Scope

### 1.1 Engineering Problems Addressed

1. **Multi-Source Instruction Drift:** Separate `AGENTS.md` files across Nix Home Manager, `$HOME`, and OpenBot Sandbox caused conflicting rules between Host and Sandbox sessions. `agent-stack` enforces one single source of truth ([config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md)) synced symmetrically to both environments.
2. **Skill Overlap and Context Bloat:** Legacy skills duplicated `pstack` workflows (`tdd`, debugging, verification) and Omarchy symlinks were registered twice. `scripts/install.sh` removes overlapping legacy symlinks while keeping `60` unmodified `pstack` skills, personal `custom-skills/`, and preserved non-overlapping skills (`grilling`).
3. **Antigravity Runtime Mismatch:** Cursor-oriented `pstack` instructions assume raw model slugs in subagent calls and custom subagents not registered by default. `agent-stack` wires upstream [pstack/docs/harness/antigravity.md](pstack/docs/harness/antigravity.md), registers `comment-sicko` globally, and maps `invoke_subagent` strictly to Antigravity tiers (`inherit-parent`, `pro`, `flash`).
4. **Soft-Rule Degradation & Meat-Proxy Verification:** Relying only on prose rules lets greenfield codebases decay while humans act as manual verifiers. `agent-stack` v2.2.1 adds red GitHub CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)), automatic Git `pre-commit` hygiene hooks (5 checks including actionable suppression blocking), `--stack python|ts` hard-check starters, day-1 `docs/FEATURE_MAP.md`, `handoff/GARDENING_QUEUE.md`, Trust Ladder / One-Way Door boundaries, `scripts/mine-transcripts.py`, and `scripts/eval-sandbox.sh`.
5. **Multi-Bot Bureaucracy vs Cross-Family Review:** Splitting one engineering loop across 4 bots broke context continuity and violated `pstack`'s single-agent design. OpenBot is streamlined to **2 bots**: `@poteto` (continuous Claude builder/architect) and `@interrogator` (fresh-context Gemini `xhigh` adversarial reviewer).

### 1.2 System Boundaries

- **Inside System Boundary:** Global `agy` instruction sync (`GLOBAL_AGENTS.md`), unmodified `backnotprop/pstack` (`60` skills, `24` principles, `comment-sicko`, Antigravity harness adapter), `custom-skills/` layer, Antigravity tier model config, OpenBot 2-bot roster and launcher (`systemd-run` memory cap), workspace scaffolding (`init-workspace.sh` with `FEATURE_MAP.md`, `GARDENING_QUEUE.md`, and Git `pre-commit` hook), hygiene gate (`verify-hygiene.sh`), transcript miner (`mine-transcripts.py`), anti-bias eval sandbox (`eval-sandbox.sh`), GitHub Actions CI, and automated smoke benchmark (`smoke-test-benchmark.sh`).
- **Outside System Boundary:** OpenBot Desktop GUI internal SQLite event store (`openbot.db`), host OS `/etc` and `/usr/share/omarchy` system directories, private `second-brain` vault notes, and upstream LLM provider APIs.

---

## 2. Single-Track Five-Layer Architecture

Full architectural decomposition and control flow live in [ARCHITECTURE.md](ARCHITECTURE.md).

| Layer | Source of Truth | Sync Target (`scripts/install.sh`) | Responsibility |
|---|---|---|---|
| **Layer 0: Runtime & CI** | `mise` (`agy`), [openbot/openbot-sandbox](openbot/openbot-sandbox), [.github/workflows/ci.yml](.github/workflows/ci.yml) | Host, Sandbox & GitHub Actions | Single CLI runtime (`agy`), `systemd-run` cgroup cap (`MemoryHigh=5G`, `MemoryMax=6G`, `TasksMax=512`), automated CI enforcement |
| **Layer 1: Global Rules** | [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) | `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` | Static append-only global prefix (`<= 60` lines), permanent taste, host guardrails, and `agy` adapter pointer |
| **Layer 2: Skills, Agents & Models** | `pstack/skills/` (`60`), `custom-skills/`, `pstack/agents/comment-sicko.md`, [config/pstack-models.md](config/pstack-models.md) | `~/.agents/skills/`, `~/.gemini/config/agents/`, `~/.agents/pstack-models.md` (Host + Sandbox + per-agent OpenBot dirs) | Unmodified `backnotprop/pstack` + personal skills ("own set of knives"), global `comment-sicko`, valid Antigravity `invoke_subagent` tiers |
| **Layer 3: Tools, Plugins & Telemetry** | `agy` MCP servers, `~/.gemini/config/plugins/`, [scripts/mine-transcripts.py](scripts/mine-transcripts.py), [scripts/eval-sandbox.sh](scripts/eval-sandbox.sh) | Host & Sandbox | Always-on MCP (`second-brain`, `graphify`), secret-redacted transcript mining, and anti-bias skill evaluation sandboxes |
| **Layer 4: Project Contract & Hooks** | [openbot/WORKSPACE_AGENTS_TEMPLATE.md](openbot/WORKSPACE_AGENTS_TEMPLATE.md), [openbot/BRIEF_TEMPLATE.md](openbot/BRIEF_TEMPLATE.md), [openbot/ROADMAP_TEMPLATE.md](openbot/ROADMAP_TEMPLATE.md), [openbot/FEATURE_MAP_TEMPLATE.md](openbot/FEATURE_MAP_TEMPLATE.md), [openbot/GARDENING_QUEUE_TEMPLATE.md](openbot/GARDENING_QUEUE_TEMPLATE.md), [openbot/PULL_REQUEST_TEMPLATE.md](openbot/PULL_REQUEST_TEMPLATE.md) | `<workspace>/AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `.git/hooks/pre-commit`, `.git/hooks/pre-push` | Wang 4-Step + Prototyping, interruptible Slice Roadmap, Feature Map day-1, Pattern Buffer Queue, and managed Git `pre-commit`/`pre-push` hygiene hooks |

<img src="docs/assets/five-layer-architecture.svg" alt="Five-layer architecture: each layer with its source of truth, sync target and responsibility" width="100%">

<img src="docs/assets/sync-and-symmetry.svg" alt="install.sh sync: GLOBAL_AGENTS.md, pstack skills, custom-skills, comment-sicko, model tiers and grilling synced identically to Host, OpenBot Sandbox and per-agent OpenBot directories" width="100%">

---

## 3. End-to-End Execution Workflow

```text
[Layer 1: Strategic & Discovery Layer (Alexandr Wang 4-Step + Integrated Prototyping)]
  One-Line Sanity Check -> /slice-grill (/reframe + /sharpen polished Design Tree, real-world defaults)
  -> Throwaway playbooks/prototype.md (for novel 0->1 forks) -> docs/ROADMAP.md (multi-phase-plan.md) -> Walking Skeleton
                               |
                               v  handoff/BRIEF.md + docs/ROADMAP.md + docs/FEATURE_MAP.md (scripts/init-workspace.sh)
[Layer 2: Seamless OpenBot 2-Touchpoint Execution Loop (Unmodified pstack + /slice-grill)]
  Touchpoint 1: Pre-Slice /slice-grill (1 frontier round, real-world defaults -> reply "yes", override, or interrupt ROADMAP)
                               |
                               v
  @poteto (Claude Sonnet/Opus 5.5 High, continuous /poteto-mode context, feat/<slice> <= 400 LoC)
    -> /how, /why, /blast-radius, /architect -> /tdd, /correct, /statechart, live proof
    -> /no-comments (comment-sicko) + scripts/verify-hygiene.sh --base origin/main
                               |
                               v  @mention (atomic diff + HEAD SHA + Verification Artifacts)
  @interrogator (Gemini 4 Neon XHigh, fresh context cross-family audit)
    -> /interrogate, /blast-radius, /correct, comment-sicko, /unslop
    -> handoff/REVIEW.md (PASS | NEEDS_FIX + Top Finding Fixed) + updates ROADMAP.md & FEATURE_MAP.md on PASS
                               |
                               v
  Touchpoint 2: 1-Screen Evidence Report in OpenBot -> 1-Click Push Approval -> Auto Next-Slice /slice-grill
```

<img src="docs/assets/end-to-end-workflow.svg" alt="End-to-end workflow: strategic layer in second-brain (sanity check, Wang 4-step, scorecard gates A-H) hands BRIEF.md to @poteto executing unmodified pstack, gated by verify-hygiene.sh, reviewed cross-family by @interrogator into REVIEW.md PASS or NEEDS_FIX" width="100%">

### Standard 2-Bot OpenBot Roster

| Handle | Display Name | `agy` Model Slug | Effort | Prompt Source |
|---|---|---|---|---|
| `@poteto` | Poteto Builder | `claude-sonnet-5-5-high` (`claude-opus-5-5-high` for heavy design) | `high` | [openbot/prompts/poteto.md](openbot/prompts/poteto.md) |
| `@interrogator` | Cross-Family Interrogator | `gemini-4-neon-xhigh` | `xhigh` | [openbot/prompts/interrogator.md](openbot/prompts/interrogator.md) |

<img src="docs/assets/two-bot-roster.svg" alt="OpenBot 2-bot roster: @poteto (Claude Sonnet 5.5 High, continuous builder) and @interrogator (Gemini 4 Neon XHigh, fresh-context reviewer), host constraints 15 GiB, one heavy bot, circuit breaker 3 retries" width="100%">

---

## 4. Repository Structure

```text
agent-stack/
├── .github/workflows/ci.yml          # Automated CI: syntax, hygiene, portable smoke benchmark, privacy
├── AGENTS.md                         # Repository-local agent instructions
├── ARCHITECTURE.md                   # Five-layer architecture, component contracts, and control flow
├── CHANGELOG.md                      # Version history (v1.0.0 -> v2.3.0)
├── README.md                         # System overview, workflow, validation, quickstart
├── config/
│   ├── GLOBAL_AGENTS.md              # Single-track global rules (Host + Sandbox, <= 60 lines)
│   └── pstack-models.md              # Antigravity invoke_subagent tier config
├── custom-skills/                    # Personal skills ("your own set of knives", synced by install.sh)
│   ├── README.md                     # Authoring, collision protection, and anti-bias eval guide
│   └── slice-grill/SKILL.md          # Pre-polished /reframe + /sharpen + Design-Tree /slice-grill skill
├── docs/
│   ├── assets/                       # Visual Explainer SVG figures (architecture, workflow, scoreboard)
│   ├── HUMAN_MERGE_GATE.md           # Solo Evidence Gate & Seamless OpenBot 2-Touchpoint protocol
│   ├── OPENBOT_SETUP.md              # OpenBot sandbox layout, 2-bot GUI/CLI boundary, and repo-scoped PAT setup
│   ├── PERSONAL_PREFERENCES.md       # Curated permanent taste and GitHub doc standards
│   ├── PSTACK_WORKFLOW_GUIDEBOOK.md  # Complete pstack + Lauren Tan V1-V5 guidebook and 18 QnAs
│   └── WORKFLOW_STANDARD.md          # Strategic + Execution two-layer operating standard
├── openbot/
│   ├── BRIEF_TEMPLATE.md             # Compact Strategic Brief with Wang 4-Step + Integrated Prototyping
│   ├── FEATURE_MAP_TEMPLATE.md       # Day-1 Feature Map template for live verification skills
│   ├── GARDENING_QUEUE_TEMPLATE.md   # Pattern Buffer Queue for systemic lint/CI promotion
│   ├── PULL_REQUEST_TEMPLATE.md      # Optional PR template for branch pushes
│   ├── ROADMAP_TEMPLATE.md           # Interruptible <= 60-line Slice Roadmap template (multi-phase-plan)
│   ├── WORKSPACE_AGENTS_TEMPLATE.md  # Project-level AGENTS.md template (Seamless 2-Touchpoint, Atomic Slices)
│   ├── bots.json                     # Canonical 2-bot OpenBot roster definition
│   ├── openbot-sandbox               # Portable systemd-run memory-capped OpenBot launcher
│   ├── prompts/
│   │   ├── poteto.md                 # System prompt for @poteto (Verification Artifacts first)
│   │   └── interrogator.md           # System prompt for @interrogator (cross-family audit)
│   └── stacks/
│       ├── python/pyproject.toml     # Day-1 strict ruff/mypy/hypothesis/import-linter starter
│       └── ts/eslint.boundaries.mjs  # Day-1 actionable ESLint ban (useEffect, timers, boundaries)
├── pstack/                           # Verbatim unmodified upstream backnotprop/pstack (60 skills)
│   ├── agents/                       # comment-sicko.md, poteto-agent.md
│   ├── docs/harness/antigravity.md   # Official Cursor-to-Antigravity mapping
│   └── skills/                       # 60 upstream skills and 24 engineering principles
└── scripts/
    ├── install.sh                    # Symmetrical Host + Sandbox + per-agent OpenBot sync
    ├── init-workspace.sh             # Scaffolds AGENTS/BRIEF/ROADMAP/FEATURE_MAP/GARDENING + pre-commit/pre-push hooks
    ├── verify-hygiene.sh             # Deterministic anti-cheat and secret hygiene gate
    ├── mine-transcripts.py           # Secret-redacted Antigravity transcript.jsonl failure miner
    ├── eval-sandbox.sh               # Anti-bias neutrally named /tmp/work-task-* eval launcher
    └── smoke-test-benchmark.sh       # Automated 25-check / 100-point verification suite
```

---

## 5. Empirical Validation and Benchmark Scoreboard

Run `bash scripts/smoke-test-benchmark.sh` and `bash scripts/verify-hygiene.sh .` after any change.

| Verification Suite | Scope | Score / Result | Status |
|---|---|---|---|
| **1. Upstream Integrity & CI** | 60 `backnotprop/pstack` skills, 4 key new skills, `antigravity.md`, `comment-sicko.md`, `.github/workflows/ci.yml`, `custom-skills/` | `20 / 20` | **PASS** |
| **2. Host & Sandbox Symmetry** | Non-Nix `GLOBAL_AGENTS.md` on Host & Sandbox, stale `~/AGENTS.md` removed, valid `skills.json`, global `comment-sicko`, 60 `pstack` + custom + `grilling` (`0` overlaps/dupes) | `24 / 24` | **PASS** |
| **3. OpenBot 2-Bot & Tier Config** | Valid 2-bot `bots.json`, 2 prompt files, all `OpenBot/Agents/agent-*` dirs synced (`>= 60` skills, `0` broken symlinks), Antigravity-only tiers | `16 / 16` | **PASS** |
| **4. E2E CLI Contracts, Stack Starters & Actionable Hygiene Hook** | `install.sh` & `init-workspace.sh` `--help`/`--dry-run` (zero side effects); `--stack python|ts` scaffolds templates, valid `pyproject.toml`/`eslint.boundaries.mjs`, DX Foundations & Gotchas, and managed Git `pre-commit` hook; `verify-hygiene.sh --json` valid PASS JSON + blocks anti-cheat skip/`assert True` and lint/type suppressions | `28 / 28` | **PASS** |
| **5. Transcript Mining & Anti-Bias Eval** | `mine-transcripts.py` detects failures & redacts secrets on synthetic JSONL; `eval-sandbox.sh` creates neutral `/tmp/work-task-*` Git sandbox free of `eval`/`test`/`grade` tokens | `12 / 12` | **PASS** |
| **Total Smoke Benchmark** | `bash scripts/smoke-test-benchmark.sh` (`24` checks) | **`100 / 100 (100%)`** | **VERIFIED** |
| **Repository Hygiene Gate** | `bash scripts/verify-hygiene.sh .` (whitespace, sensitive files, code anti-cheat diff, actionable suppression block, raw secrets) | **`5 / 5`** | **PASS** |

<img src="docs/assets/benchmark-scoreboard.svg" alt="Smoke benchmark scoreboard: upstream integrity and CI 20/20, host and sandbox symmetry 24/24, OpenBot 2-bot and tier config 16/16, E2E workspace stack starters and actionable hygiene hook 28/28, transcript mining and anti-bias eval 12/12 - total 100/100, hygiene gate 5/5 PASS" width="100%">

<img src="docs/assets/hygiene-and-safety-gates.svg" alt="Hygiene and safety gates: verify-hygiene.sh checks whitespace, sensitive files, anti-cheat markers and secret patterns, enforced by a managed pre-commit hook and GitHub Actions CI; negative test blocks dirty commits; sandbox capped at MemoryHigh 5G, MemoryMax 6G, TasksMax 512" width="100%">

---

## 6. Quickstart

```bash
# 1. Sync Host + OpenBot Sandbox (GLOBAL_AGENTS.md, 60 pstack + custom skills, comment-sicko, model tiers)
bash scripts/install.sh

# 2. Verify full installation symmetry and all E2E tools (expects 100/100)
bash scripts/smoke-test-benchmark.sh

# 3. Scaffold a new project workspace (add --stack python or --stack ts for day-1 hard-check starters)
bash scripts/init-workspace.sh ~/Work/openbot-sandbox/workspaces/<project-name> --stack python

# 4. Run deterministic hygiene gate manually before handing off a diff to @interrogator
bash scripts/verify-hygiene.sh ~/Work/openbot-sandbox/workspaces/<project-name>

# 5. Mine recent Antigravity transcripts for recurring failures before /reflect or /correct
python3 scripts/mine-transcripts.py --limit 20

# 6. Create an anti-bias neutrally named sandbox before evaluating a skill or prompt edit
bash scripts/eval-sandbox.sh
```

---

## 7. Documentation Reading Order

1. [README.md](README.md) - System overview, architecture summary, validation scoreboard, and quickstart.
2. [ARCHITECTURE.md](ARCHITECTURE.md) - Five-layer architectural decomposition, component contracts, and control flow.
3. [docs/PSTACK_WORKFLOW_GUIDEBOOK.md](docs/PSTACK_WORKFLOW_GUIDEBOOK.md) - Complete `pstack` customer journey, Lauren Tan V1-V5 principles, full catalogs (22 playbooks, 24 principles, 60 skills), residual gaps, and 18 anti-critique QnAs.
4. [docs/WORKFLOW_STANDARD.md](docs/WORKFLOW_STANDARD.md) - Two-layer Strategic-to-Execution workflow, Trust Ladder, One-Way Door boundaries, and guardrails.
5. [docs/HUMAN_MERGE_GATE.md](docs/HUMAN_MERGE_GATE.md) - Size-bounded 4-Step Active Review Loop, anti-atrophy cadence, and PR merge triggers for Model 2.
6. [docs/OPENBOT_SETUP.md](docs/OPENBOT_SETUP.md) - OpenBot GUI vs CLI automation boundary, 2-bot setup, and repo-scoped PAT PR delivery.
7. [docs/PERSONAL_PREFERENCES.md](docs/PERSONAL_PREFERENCES.md) - Permanent writing, epistemic, commit style, GitHub documentation, and host preferences.
8. [pstack/docs/harness/antigravity.md](pstack/docs/harness/antigravity.md) - Official Antigravity (`agy`) harness mapping for `pstack`.
9. [CHANGELOG.md](CHANGELOG.md) - Release history.

---

## 8. References and Provenance

| Component | Upstream Source | Provenance | License |
|---|---|---|---|
| **pstack Methodology & Skills** | [cursor/plugins (pstack)](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (`@poteto`) | Vendored via cross-harness mirror | MIT |
| **Cross-Harness Mirror & Antigravity Adapter** | [backnotprop/pstack](https://github.com/backnotprop/pstack) | Vendored verbatim under `pstack/` (`0` local edits) | MIT |
| **Agent Skills Format** | [agentskills.io](https://agentskills.io) | Standard `SKILL.md` frontmatter and discovery layout | Open Standard |
