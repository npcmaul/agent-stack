# System Architecture (`agent-stack` v3.1 - Unified Hybrid Physical 2-Layer Core)

This document defines the empirically benchmarked **Hybrid Physical 2-Layer** architecture of `agent-stack` v3.1.
It unifies active `agy` + OpenBot execution (`adapters/agy-openbot/`) and future Hermes Agent `v1.0.2+` execution (`adapters/hermes/`) over a single harness-agnostic `core/`.

---

## 1. Empirical Engineering Principles (Earned via Local Benchmarks)

1. **Hybrid Physical 2-Layer, Direct Single-Context Default:** Live isolated `agy` benchmarks proved default 2-hop nesting (`L1 -> L2 Sub-Orchestrator -> 3x L3`) scored identically (`12/12`) to 1-hop direct execution while burning `3.82x` total tokens (`2.69M` vs `704k`), `4.17x` LLM turns (`50` vs `12`), and running `68.4%` slower (`617s` vs `367s`). Therefore, `@orchestrator` (Layer 1) routes to autonomous Layer 2 domain bots (`@swe`, `@harness`, `@ds`) that execute **directly in one continuous context** by default, spawning `<= 2` disjoint subagents ONLY for `> 400` LoC splits, breadth-first sweeps, or parallel evals when RAM `< 80%`.
2. **True Cross-Family Verification Without a 5th Bot:** `@orchestrator` runs **Gemini 4 Neon XHigh** (planning, routing, and Verification-First auditing) while `@swe`, `@harness`, and `@ds` build on **Claude 5.5** (`sonnet-5-5-high`, `opus-5-5-high` alt).
3. **Compact SkillsBeat Bloated Packs (SkillsBench + Local Proof):** Local A/B testing on `flash` proved 3 compact domain skills (`~900` tokens) lifted behavioral pass rate from `9/12` (`75%`, purple/Inter slop + `# noqa`) to `12/12` (`100%`, `+25 pp`, zero suppressions) while using `9.2%` fewer total tokens (`573k` vs `631k`). `core/skills/manifest.json` curates exactly `33` skills (`74.4%` reduction from `129` installed skills) and isolates global `vercel-plugin` and `data-agent-kit-plugin` bloat (`--isolate-host-plugins`).
4. **Full Product-to-Engineering Craft:** Every UI repo ships a persistent root **`DESIGN.md`** (5 Design Genres, Taste Dials, OKLCH tokens, 6 Behavioral Retention Mechanics, edge-state/Undo rules) paired with phase-gated `taste-frontend` (landing) OR `impeccable-product` (complex apps) -> `motion-craft` (`emilkowalski` physics) -> `browser-verify-cli` (`agent-browser`, `82-93%` cheaper than `playwright-mcp`).
5. **90% Hardware Envelope With Explicit Warning Guards:** `scripts/resource-guard.sh` allows full local throughput (`< 80%` RAM: `2` disjoint jobs, `6 GiB` Docker / `9G-11G` OpenBot cgroup), emits warnings and throttles to `1` at `80-89%`, and blocks heavy spawns at `>= 90%` (`~13.8 GiB`) to protect Omarchy/Hyprland.

---

## 2. Four-Bot Cross-Family Topology & Priority Weighting

| Bot | Layer | Priority | Model Family & Slug | Owned Core Skills | Primary Artifacts & Gates |
|---|---|---|---|---|---|
| **`@orchestrator`** | L1 (Sole User Contact) | `100%` | Gemini (`gemini-4-neon-xhigh`) | `9` L1 + `11` shared (`20`) | `BRIEF.md`, `DESIGN.md`, `ROADMAP.md`, `REVIEW.md` (`review.schema.json`), `second-brain` & `graphify` MCP |
| **`@swe`** | L2 Autonomous Branch | `45%` | Claude (`claude-sonnet-5-5-high`) | `4` SWE + `11` shared (`15`) | `DESIGN.md`, `taste-frontend` OR `impeccable-product`, `motion-craft`, `browser-verify-cli`, `tsc`/`eslint` |
| **`@harness`** | L2 Autonomous Branch | `35%` | Claude (`claude-sonnet-5-5-high`) | `5` Harness + `11` shared (`16`) | Deterministic-before-LLM, `memory-reliability` (SHA-256 anti-echo), `Promptfoo`/`Inspect AI`, `mcp-builder` |
| **`@ds`** | L2 Autonomous Branch | `20%` | Claude (`claude-sonnet-5-5-high`) | `4` DS + `11` shared (`15`) | DuckDB/`marimo`/`uv`/MLflow, `ds-repro-guard` (2x SHA-256 determinism + counterfactual leakage test) |

---

## 3. Portable Core vs. Thin Runtime Adapters

| Subsystem | Portable Core (`core/`) | Active Adapter (`adapters/agy-openbot/`) | Future Adapter (`adapters/hermes/`) |
|---|---|---|---|
| **Rules & Prompts** | `config/GLOBAL_AGENTS.md`, `core/rules/PRINCIPLES.md`, `core/prompts/*.md` | Symlinked to `~/.gemini/AGENTS.md` + OpenBot GUI prompts | Copied to `~/.hermes/profiles/<role>/SOUL.md` |
| **Skills (`33` Curated)** | `core/skills/manifest.json` (`16` verbatim `pstack` + `17` domain skills) | Symlinked via `scripts/install.sh` (optional per-bot `agent-roles.json` scoping) | Copied via `cp -a` (Docker `hermes-skills-safe` compliant) |
| **Contracts & Schemas** | `DESIGN_TEMPLATE.md`, `BRIEF_TEMPLATE.md`, `ROADMAP_TEMPLATE.md`, `branch-handoff.schema.json`, `review.schema.json` | File handoffs + `@mention` triggers | Hermes `kanban.db` + native `delegate_task` JSON contracts |
| **Containment & Guards** | `scripts/resource-guard.sh`, `scripts/verify-hygiene.sh`, `scripts/eval-sandbox.sh` | `openbot-sandbox` (`MemoryHigh=9G`, `MemoryMax=11G`) + `mine-transcripts.py` | Hardened `6144 MB` / `4 CPU` Docker + `hermes verify` + `state.db` |
