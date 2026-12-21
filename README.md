<div align="center">

# agent-stack (`v3.1.0`)

**Empirically benchmarked Hybrid Physical 2-Layer AI engineering & product-building stack: 4-bot cross-family orchestration (`@orchestrator` Gemini 4 Neon XHigh + `@swe`/`@harness`/`@ds` Claude 5.5), `33` curated SkillsBench-compliant skills, persistent `DESIGN.md` ultra-taste UI/motion craft, deterministic eval/leakage gates, `90%` hardware guard, and zero-rewrite portability from `agy`/OpenBot to Hermes Agent `v1.0.2+`.**

[![CI](https://github.com/npcmaul/agent-stack/actions/workflows/ci.yml/badge.svg)](.github/workflows/ci.yml)
[![Topology: 4-Bot Cross-Family](https://img.shields.io/badge/Topology-4--Bot%20Cross--Family%20(L1%20Gemini%20%2B%20L2%20Claude)-0A66C2.svg)](ARCHITECTURE.md)
[![Skills: 33 Curated](https://img.shields.io/badge/Skills-33%20Curated%20(-74.4%25%20Bloat)-2E8555.svg)](core/skills/manifest.json)
[![Smoke Benchmark: 100/100](https://img.shields.io/badge/Smoke%20Benchmark-100%2F100%20PASS-brightgreen.svg)](scripts/smoke-test-benchmark.sh)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](pstack/LICENSE)

</div>

`agent-stack` v3.1 unifies end-to-end **Product Discovery, Market-Fit Strategy, Ultra-Taste UI/UX & Motion, Agent Harness Engineering, and Local-First Data Science** for an Omarchy Linux (`15 GiB` RAM, `16` threads, RTX 2050 `4 GB` VRAM, strict zero-billing first) solo workstation.
Every architectural decision is backed by isolated local `agy` benchmarks and real ecosystem adoption proof rather than habit or hype.

---

## 1. Empirical Findings That Govern v3.1

| Benchmark / Audit | Measured Result | Architectural Consequence in v3.1 |
|---|---|---|
| **1-Hop Direct (`run-flat`) vs. 2-Hop Nested (`run-nested`)** | Identical `12/12` pass rate, but nesting burned **`3.82x` total tokens** (`2.69M` vs `704k`), **`4.17x` turns** (`50` vs `12`), ran **`68.4%` slower** (`617s` vs `367s`), and missed prompt cache on Stage 2 (`23,991` cold tokens). | Layer 2 bots execute **directly in one continuous context** by default; spawn `<= 2` disjoint subagents ONLY for `> 400` LoC splits, breadth-first sweeps, or parallel evals when RAM `< 80%`. |
| **Compact Skills (`skill-guided`) vs. Vanilla (`skill-vanilla`) on `flash`** | Adding 3 compact branch skills (`~900` tok) lifted pass rate from **`9/12` (`75%`, purple/Inter slop + `# noqa`)** to **`12/12` (`100%`, `+25 pp`, `0` suppressions)** while running **`3.4%` faster** and using **`9.2%` fewer tokens** (`573k` vs `631k`). | Replaced `129` bloated global skills with **`33` curated, compact (`<= 180` lines) skills** (`74.4%` subtraction) scoped per bot (`15-20` visible, `<= 2` active per task phase). |
| **Host Turn-1 Context Audit (`transcript.jsonl`)** | Every `agy` subagent spawn paid **`22.7k-23.5k` cold Turn-1 tokens** because of always-on host `vercel-plugin` (`40` skills / `296` MCP) + `data-agent-kit-plugin` (`22` skills / `148` MCP). | `scripts/install.sh --isolate-host-plugins` moves bloated vendor plugins into opt-in `~/.gemini/config/plugins-disabled/`, keeping only lean `second-brain` (`9` tools) + `graphify` (`12` tools). |

---

## 2. Four-Bot Cross-Family Architecture (`User <-> L1 -> L2`)

- **Layer 1 - `@orchestrator` (`gemini-4-neon-xhigh`, Sole User Point of Contact):**
  - Owns problem discovery (`product-discovery` 5-Part Filter + B2B Mom Test), offer/pricing/constraint strategy (`strategy-offer` Opposites Game + 4 Offer Levers + PRV/RACE/Mosy 6), FDE deployment (`fde-deploy` messy workflow capture + shadow mode + Revenue/Risk/Cost ROI), on-demand launch (`gtm-growth-loop`), Executive Presence `intent-grill`, architecture (`DESIGN.md`, `BRIEF.md`, `ROADMAP.md`), branch routing, and independent **cross-family Verification-First auditing**.
- **Layer 2 - `@swe` (`claude-sonnet-5-5-high`, `45%` Priority):**
  - Reads root **`DESIGN.md`** (5 Design Genres, Taste Dials, OKLCH tokens, 6 Behavioral Retention hooks, Live-Value Onboarding) -> phase-gates **`taste-frontend`** (`Leonxlnx/taste-skill`, landing/hero) OR **`impeccable-product`** (`pbakaus/impeccable`, complex apps/dashboards + Undo/edge-states) -> **`motion-craft`** (`emilkowalski/skills` physics springs & `prefers-reduced-motion`) -> **`browser-verify-cli`** (`vercel-labs/agent-browser` CLI break-testing, `82-93%` cheaper than `playwright-mcp`).
- **Layer 2 - `@harness` (`claude-sonnet-5-5-high`, `35%` Priority):**
  - Deterministic-before-LLM (`harness-eval-boundary`), bi-temporal trust + dependency invalidation + SHA-256 anti-echo (`memory-reliability`), `Promptfoo` CI + `Inspect AI` trajectories (`eval-hillclimb`), `< 25`-tool MCPs (`mcp-builder`), and neutral-sandbox `skill-creator`.
- **Layer 2 - `@ds` (`claude-sonnet-5-5-high`, `20%` Priority):**
  - Local-first `uv` + DuckDB/Polars + reactive `marimo` + MLflow (`marimo-reactive`), DS-STAR + AIDE tree-search (`ds-experiment-loop`), split-first zero-leakage + 2x bit-identical SHA-256 + counterfactual leakage test (`ds-repro-guard`), and `benchmark-checklist`.

---

## 3. Repository Structure

```text
agent-stack/
├── .github/workflows/ci.yml          # Syntax, hygiene, schema, skill-size caps, isolated 100-pt smoke benchmark
├── AGENTS.md                         # Repo-local contract
├── ARCHITECTURE.md                   # Hybrid Physical 2-Layer blueprint & empirical rationale
├── CHANGELOG.md                      # Version history (v1.0.0 -> v3.1.0)
├── config/
│   ├── GLOBAL_AGENTS.md              # Static append-only global prefix (<= 60 lines)
│   └── pstack-models.md              # Valid Antigravity invoke_subagent tiers
├── core/                             # 100% HARNESS-AGNOSTIC PORTABLE CORE
│   ├── rules/PRINCIPLES.md           # Distilled 24 Lauren Tan + actionable product/design/memory principles
│   ├── prompts/                      # orchestrator.md, swe.md, harness.md, ds.md (all <= 2000 chars)
│   ├── skills/                       # manifest.json (33 curated skills: l1/, swe/, harness/, ds/, shared)
│   ├── contracts/                    # DESIGN_TEMPLATE.md, BRIEF, ROADMAP, FEATURE_MAP, GARDENING, JSON schemas
│   └── stacks/                       # ts-react/, python-harness/ (Promptfoo), python-ds/ (leakage guard)
├── adapters/
│   ├── agy-openbot/                  # ACTIVE: 4-bot bots.json, openbot-sandbox (9G/11G), install.sh
│   └── hermes/                       # POST-2027-01-09 DROP-IN: 4 profiles (6 GiB Docker), MIGRATION_CHECKLIST.md
├── pstack/                           # Verbatim unmodified upstream backnotprop/pstack (0 local edits)
├── vendor/UPSTREAM_SOURCES.md        # MIT provenance, adoption proof, and companion CLI commands
└── scripts/                          # install.sh, init-workspace.sh, resource-guard.sh, verify-hygiene.sh, smoke-test-benchmark.sh, eval-sandbox.sh, mine-transcripts.py
```

---

## 4. Quickstart

```bash
# 1. Sync Host + OpenBot Sandbox (33 curated skills, GLOBAL_AGENTS, PRINCIPLES, comment-sicko) and isolate bloated global plugins
bash scripts/install.sh --isolate-host-plugins

# 2. Verify full 25-check / 100-point suite and 6-check repository hygiene gate
bash scripts/smoke-test-benchmark.sh
bash scripts/verify-hygiene.sh .

# 3. Check live host utilization against the 80% warn / 90% throttle hardware guard
bash scripts/resource-guard.sh --json

# 4. Scaffold a new workspace (ts-react | python-harness | python-ds | hybrid) with DESIGN.md + hooks
bash scripts/init-workspace.sh ~/Work/openbot-sandbox/workspaces/<project-name> --stack hybrid

# 5. Preview future Hermes Agent v1.0.2+ profile provisioning (gated until post-2027-01-09 graduation)
bash adapters/hermes/install.sh --dry-run
```
