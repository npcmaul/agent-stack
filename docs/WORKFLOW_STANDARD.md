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
3. **Staged Branch Routing & Fresh-Context Audit:**
   - Route single-branch slices (`<= 400` net logic LoC) or staged waves (e.g., Wave 1 parallel `@harness` + `@ds` -> Wave 2 `@swe` consuming verified artifacts) gated by `scripts/resource-guard.sh` (`< 80%` RAM: `<= 2` disjoint jobs; `80-89%`: warn + throttle to `1`; `>= 90%`: block heavy spawns).
   - Audit every `L2 -> L1` `branch-handoff.schema.json` bundle Verification-Artifacts-First (`verify-hygiene.sh --base origin/main`, `graphify` `get_pr_impact`, SHA-256 anti-echo fact fingerprints), issue `review.schema.json` (`PASS` / `NEEDS_FIX`, `MAX_RETRIES=3`), update `ROADMAP.md` & `FEATURE_MAP.md`, persist durable lessons to `second-brain`, and present a 1-Screen Headline Report + 1-Click Push.

### Layer 2: Autonomous Domain Branches (`gemini-pro-orchestrator` / `Orchestrator (Carbon)` - Direct Single-Context Default)

All three branches run **directly in one continuous context** by default (`1-hop`) to avoid the measured `3.82x` nested token tax; they may spawn `<= 2` disjoint subagents ONLY for `> 400` LoC splits, breadth-first sweeps, or parallel eval/hypothesis runs when RAM `< 80%`:

- **`@swe` (`45%` Priority):** Reads root `DESIGN.md` -> loads ONE visual skill (`taste-frontend` for landing/hero OR `impeccable-product` for complex apps/dashboards) -> `motion-craft` (`emilkowalski` physics springs & `prefers-reduced-motion`) -> `browser-verify-cli` (`agent-browser` break-test + 1 final screenshot) -> `comment-sicko` + `verify-hygiene.sh`.
- **`@harness` (`35%` Priority):** `harness-eval-boundary` (deterministic-before-LLM, fail-closed schemas, injection barriers) -> `memory-reliability` (bi-temporal trust, unresolved conflicts, dependency invalidation, SHA-256 anti-echo) -> `eval-hillclimb` (`Promptfoo` CI + `Inspect AI` trajectories) -> `mcp-builder` (`< 25` tools) + `skill-creator`.
- **`@ds` (`20%` Priority):** `ds-experiment-loop` (DS-STAR heterogeneous profiling + AIDE tree-search + local MLflow) -> `ds-repro-guard` (split-first zero leakage, 2x bit-identical SHA-256, counterfactual test-mutation check) -> `marimo-reactive` (DuckDB/Polars/reactive notebooks -> `uv`-locked `.py` modules) + `benchmark-checklist`.

## 2. Hard Guardrails & Invariants

- **Circuit Breaker (`MAX_RETRIES=3`):** Same premise `2x` -> `attack-the-premise`; same gate `3x` -> stop and escalate raw error evidence.
- **Anti-Cheating & Privacy:** `verify-hygiene.sh` + Git `pre-commit`/`pre-push` hooks block skips, `assert True`, lint/type suppressions, `.env`/keys/`openbot.db`, `/home/<user>` leaks, em dashes, direct `main` pushes, and `SKILL.md > 250` lines.
- **Full Operational Manual:** See [GUIDEBOOK.md](GUIDEBOOK.md) for the complete Indonesian end-to-end journey, `33`-skill catalog, `DESIGN.md` craft rules, residual gap audit, and `20` anti-critique QnAs.
