<div align="center">

<img src="docs/assets/hero-five-layer-stack.svg" alt="agent-stack five-layer architecture: runtime, global rules, skills and models, tools and plugins, project contract — synced by install.sh to Host and Sandbox, smoke benchmark 100/100" width="100%">

# agent-stack

**Single-track agentic engineering execution stack built on unmodified `backnotprop/pstack`, 100% Antigravity CLI (`agy`), and 2-bot OpenBot cross-family orchestration.**

[![Upstream: backnotprop/pstack](https://img.shields.io/badge/pstack-backnotprop%2Fpstack%20(60%20skills)-blue.svg)](pstack/README.md)
[![Runtime: Antigravity CLI](https://img.shields.io/badge/Runtime-100%25%20agy-0A66C2.svg)](pstack/docs/harness/antigravity.md)
[![OpenBot: 2-Bot Cross-Family](https://img.shields.io/badge/OpenBot-2--Bot%20(%40poteto%20%2B%20%40interrogator)-2E8555.svg)](docs/OPENBOT_SETUP.md)
[![Benchmark: 100% PASS](https://img.shields.io/badge/Smoke%20Benchmark-100%2F100%20PASS-brightgreen.svg)](scripts/smoke-test-benchmark.sh)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](pstack/LICENSE)

[Purpose](#1-system-purpose-and-scope) · [Architecture](#2-single-track-five-layer-architecture) · [Workflow](#3-end-to-end-execution-workflow) · [Structure](#4-repository-structure) · [Validation](#5-empirical-validation-and-benchmark-scoreboard) · [Quickstart](#6-quickstart) · [Docs](#7-documentation-reading-order) · [References](#8-references-and-provenance)

</div>

This repository implements a streamlined, single-track agentic engineering stack for Linux (`x86_64`, `15 GiB` RAM solo workstation ceiling).
It synchronizes identical global rules, skills, subagents, and Antigravity tier configs across both Host `agy` and OpenBot Sandbox while keeping upstream `backnotprop/pstack` strictly unmodified.

---

## 1. System Purpose and Scope

### 1.1 Engineering Problems Addressed

1. **Multi-Source Instruction Drift:** Separate `AGENTS.md` files across Nix Home Manager, `$HOME`, and OpenBot Sandbox caused conflicting rules between Host and Sandbox sessions. `agent-stack` enforces one single source of truth ([config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md)) synced symmetrically to both environments.
2. **Skill Overlap and Context Bloat:** Legacy skills duplicated `pstack` workflows (`tdd`, debugging, verification) and Omarchy symlinks were registered twice. `scripts/install.sh` removes overlapping legacy symlinks while keeping `60` unmodified `pstack` skills and preserving user-selected non-overlapping skills (`grilling`).
3. **Antigravity Runtime Mismatch:** Cursor-oriented `pstack` instructions assume raw model slugs in subagent calls and custom subagents not registered by default. `agent-stack` wires upstream [pstack/docs/harness/antigravity.md](pstack/docs/harness/antigravity.md), registers `comment-sicko` globally, and maps `invoke_subagent` strictly to Antigravity tiers (`inherit-parent`, `pro`, `flash`).
4. **Multi-Bot Bureaucracy vs Cross-Family Review:** Splitting one engineering loop across 4 bots broke context continuity and violated `pstack`'s single-agent design. OpenBot is streamlined to **2 bots**: `@poteto` (continuous Claude builder/architect) and `@interrogator` (fresh-context Gemini `xhigh` adversarial reviewer).
5. **Verification Theater and Secret Leaks:** Prose-only reminders fail under iteration pressure. `scripts/verify-hygiene.sh` provides a deterministic pre-handoff gate checking whitespace, staged sensitive files, anti-cheat markers (`skip`/`xfail`/`assert True`), and raw secret patterns.

### 1.2 System Boundaries

- **Inside System Boundary:** Global `agy` instruction sync (`GLOBAL_AGENTS.md`), unmodified `backnotprop/pstack` (`60` skills, `24` principles, `comment-sicko`, Antigravity harness adapter), Antigravity tier model config, OpenBot 2-bot roster and launcher (`systemd-run` memory cap), workspace scaffolding (`init-workspace.sh`), hygiene gate (`verify-hygiene.sh`), and automated smoke benchmark (`smoke-test-benchmark.sh`).
- **Outside System Boundary:** OpenBot Desktop GUI internal SQLite event store (`openbot.db`), host OS `/etc` and `/usr/share/omarchy` system directories, private `second-brain` vault notes, and upstream LLM provider APIs.

---

## 2. Single-Track Five-Layer Architecture

Full architectural decomposition and control flow live in [ARCHITECTURE.md](ARCHITECTURE.md).

| Layer | Source of Truth | Sync Target (`scripts/install.sh`) | Responsibility |
|---|---|---|---|
| **Layer 0: Runtime** | `mise` (`agy`) + [openbot/openbot-sandbox](openbot/openbot-sandbox) | Host & Sandbox | Single CLI runtime (`agy`), `systemd-run` cgroup cap (`MemoryHigh=5G`, `MemoryMax=6G`, `TasksMax=512`) |
| **Layer 1: Global Rules** | [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) | `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` | Static append-only global prefix (`<= 60` lines), permanent taste, host guardrails, and `agy` adapter pointer |
| **Layer 2: Skills, Agents & Models** | `pstack/skills/` (`60`), `pstack/agents/comment-sicko.md`, [config/pstack-models.md](config/pstack-models.md) | `~/.agents/skills/`, `~/.gemini/config/agents/`, `~/.agents/pstack-models.md` (Host + Sandbox + per-agent OpenBot dirs) | Unmodified `backnotprop/pstack` execution capabilities, global `comment-sicko`, valid Antigravity `invoke_subagent` tiers |
| **Layer 3: Tools & Plugins** | `agy` MCP servers & `~/.gemini/config/plugins/` | Host & Sandbox | Always-on MCP tools (`second-brain`, `graphify`) and host plugins preserved cleanly |
| **Layer 4: Project Contract** | [openbot/WORKSPACE_AGENTS_TEMPLATE.md](openbot/WORKSPACE_AGENTS_TEMPLATE.md) + [openbot/BRIEF_TEMPLATE.md](openbot/BRIEF_TEMPLATE.md) | `<workspace>/AGENTS.md` + `<workspace>/handoff/BRIEF.md` via `scripts/init-workspace.sh` | Per-project contract, Strategic Layer handoff brief, and `@interrogator` review output (`handoff/REVIEW.md`) |

<img src="docs/assets/five-layer-architecture.svg" alt="Five-layer architecture: each layer with its source of truth, sync target and responsibility" width="100%">

<img src="docs/assets/sync-and-symmetry.svg" alt="install.sh sync: GLOBAL_AGENTS.md, pstack skills, comment-sicko, model tiers and grilling synced identically to Host, OpenBot Sandbox and per-agent OpenBot directories" width="100%">

---

## 3. End-to-End Execution Workflow

```text
[Layer 1: Strategic Layer (second-brain)]
  One-Line Sanity Check -> Alexandr Wang 4-Step -> Scorecard Gates A-H
                               |
                               v  handoff/BRIEF.md (via scripts/init-workspace.sh)
[Layer 2: Execution Layer (In-Repo, Unmodified backnotprop/pstack)]
  @poteto (Claude Sonnet/Opus 5.5 High, continuous /poteto-mode context)
    -> /how, /why, /blast-radius, /architect
    -> /tdd, /correct, /statechart, /create-verification-skill
    -> /no-comments (comment-sicko) + scripts/verify-hygiene.sh
                               |
                               v  @mention (diff + fresh runtime evidence)
  @interrogator (Gemini 4 Neon XHigh, fresh context cross-family audit)
    -> /interrogate, /blast-radius, /correct, comment-sicko, /unslop
    -> handoff/REVIEW.md (PASS | NEEDS_FIX)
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
├── AGENTS.md                         # Repository-local agent instructions
├── ARCHITECTURE.md                   # Five-layer architecture and control flow
├── CHANGELOG.md                      # Version history (v1.0.0 -> v2.0.0)
├── README.md                         # System overview, workflow, validation, quickstart
├── config/
│   ├── GLOBAL_AGENTS.md              # Single-track global rules (Host + Sandbox)
│   └── pstack-models.md              # Antigravity invoke_subagent tier config
├── docs/
│   ├── OPENBOT_SETUP.md              # OpenBot sandbox layout and 2-bot GUI/CLI boundary
│   ├── PERSONAL_PREFERENCES.md       # Curated permanent taste and GitHub doc standards
│   └── WORKFLOW_STANDARD.md          # Strategic + Execution two-layer operating standard
├── openbot/
│   ├── BRIEF_TEMPLATE.md             # Strategic Layer -> Execution Layer handoff brief
│   ├── WORKSPACE_AGENTS_TEMPLATE.md  # Project-level AGENTS.md template
│   ├── bots.json                     # Canonical 2-bot OpenBot roster definition
│   ├── openbot-sandbox               # Portable systemd-run memory-capped OpenBot launcher
│   └── prompts/
│       ├── poteto.md                 # System prompt for @poteto
│       └── interrogator.md           # System prompt for @interrogator
├── pstack/                           # Verbatim unmodified upstream backnotprop/pstack (60 skills)
│   ├── agents/                       # comment-sicko.md, poteto-agent.md
│   ├── docs/harness/antigravity.md   # Official Cursor-to-Antigravity mapping
│   └── skills/                       # 60 upstream skills and 24 engineering principles
└── scripts/
    ├── install.sh                    # Symmetrical Host + Sandbox + per-agent OpenBot sync
    ├── init-workspace.sh             # Scaffolds AGENTS.md and handoff/BRIEF.md in workspaces
    ├── verify-hygiene.sh             # Deterministic anti-cheat and secret hygiene gate
    └── smoke-test-benchmark.sh       # Automated 17-check / 100-point verification suite
```

---

## 5. Empirical Validation and Benchmark Scoreboard

Run `bash scripts/smoke-test-benchmark.sh` and `bash scripts/verify-hygiene.sh .` after any change.

| Verification Suite | Scope | Score / Result | Status |
|---|---|---|---|
| **1. Upstream Integrity** | 60 `backnotprop/pstack` skills, 4 key new skills (`correct`, `statechart`, `create-formal-verification-skill`, `poteto-help`), `antigravity.md`, `comment-sicko.md` | `20 / 20` | **PASS** |
| **2. Host & Sandbox Symmetry** | Non-Nix `GLOBAL_AGENTS.md` on Host & Sandbox, stale `~/AGENTS.md` removed, valid `skills.json`, global `comment-sicko`, 60 `pstack` + 1 `grilling` (`0` overlaps/dupes) | `30 / 30` | **PASS** |
| **3. OpenBot 2-Bot & Tier Config** | Valid 2-bot `bots.json`, 2 prompt files, all `OpenBot/Agents/agent-*` dirs synced (`>= 60` skills, `0` broken symlinks), Antigravity-only tiers in `pstack-models.md` | `20 / 20` | **PASS** |
| **4. E2E Functional & Negative Tests** | `init-workspace.sh` scaffold, `verify-hygiene.sh` PASS on clean repo, `verify-hygiene.sh` BLOCK on injected `@pytest.mark.skip` + `assert True` | `30 / 30` | **PASS** |
| **Total Smoke Benchmark** | `bash scripts/smoke-test-benchmark.sh` | **`100 / 100 (100%)`** | **VERIFIED** |
| **Repository Hygiene Gate** | `bash scripts/verify-hygiene.sh .` (whitespace, sensitive files, anti-cheat diff, raw secrets) | **`4 / 4`** | **PASS** |

<img src="docs/assets/benchmark-scoreboard.svg" alt="Smoke benchmark scoreboard: upstream integrity 20/20, host and sandbox symmetry 30/30, OpenBot 2-bot and tier config 20/20, E2E functional and negative tests 30/30 — total 100/100, hygiene gate 4/4 PASS" width="100%">

<img src="docs/assets/hygiene-and-safety-gates.svg" alt="Hygiene and safety gates: verify-hygiene.sh checks whitespace, sensitive files, anti-cheat markers and secret patterns; negative test blocks dirty work; sandbox capped at MemoryHigh 5G, MemoryMax 6G, TasksMax 512" width="100%">

---

## 6. Quickstart

```bash
# 1. Sync Host + OpenBot Sandbox (GLOBAL_AGENTS.md, 60 pstack skills, comment-sicko, model tiers)
bash scripts/install.sh

# 2. Verify full installation symmetry and E2E scripts (expects 100/100)
bash scripts/smoke-test-benchmark.sh

# 3. Scaffold a new project workspace
bash scripts/init-workspace.sh ~/Work/openbot-sandbox/workspaces/<project-name>

# 4. Run deterministic hygiene gate before handing off a diff to @interrogator
bash scripts/verify-hygiene.sh ~/Work/openbot-sandbox/workspaces/<project-name>
```

---

## 7. Documentation Reading Order

1. [README.md](README.md) - System overview, architecture summary, validation scoreboard, and quickstart.
2. [ARCHITECTURE.md](ARCHITECTURE.md) - Five-layer architectural decomposition, control flow, and invariants.
3. [docs/WORKFLOW_STANDARD.md](docs/WORKFLOW_STANDARD.md) - Two-layer Strategic-to-Execution workflow and guardrails.
4. [docs/OPENBOT_SETUP.md](docs/OPENBOT_SETUP.md) - OpenBot GUI vs CLI automation boundary and 2-bot setup.
5. [docs/PERSONAL_PREFERENCES.md](docs/PERSONAL_PREFERENCES.md) - Permanent writing, epistemic, GitHub documentation, and host preferences.
6. [pstack/docs/harness/antigravity.md](pstack/docs/harness/antigravity.md) - Official Antigravity (`agy`) harness mapping for `pstack`.
7. [CHANGELOG.md](CHANGELOG.md) - Release history.

---

## 8. References and Provenance

| Component | Upstream Source | Provenance | License |
|---|---|---|---|
| **pstack Methodology & Skills** | [cursor/plugins (pstack)](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (`@poteto`) | Vendored via cross-harness mirror | MIT |
| **Cross-Harness Mirror & Antigravity Adapter** | [backnotprop/pstack](https://github.com/backnotprop/pstack) | Vendored verbatim under `pstack/` (`0` local edits) | MIT |
| **Agent Skills Format** | [agentskills.io](https://agentskills.io) | Standard `SKILL.md` frontmatter and discovery layout | Open Standard |
