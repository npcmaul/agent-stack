# Project Agent Contract (`agent-stack` v3.1 - Hybrid Physical 2-Layer)

## 1. Hybrid Physical 2-Layer Workflow (`User <-> @orchestrator -> L2 Branches`)

1. **Layer 1 (`@orchestrator`, `gemini-4-neon-xhigh` - Sole User Contact & Verification Gate):**
   - Owns discovery (`product-discovery`, `strategy-offer`, `fde-deploy`), `intent-grill` (silent `/reframe` + `/sharpen`, 1 round of 2-4 zero-strawman options with real-world defaults), architecture (`DESIGN.md`, `handoff/BRIEF.md <= 55` lines, `docs/ROADMAP.md <= 60` lines), branch routing, and L2-Isolated Verification-First Review (escalating to Tier 2/3 fresh-context audit by risk).
   - Communicates with Executive Presence: Headline First, Story Before Specs, probabilities/data over hedging, plain dashes only.
2. **Layer 2 (Autonomous Domain Branches on `gemini-pro-orchestrator` / `Orchestrator (Carbon)` - Direct Single-Context Default):**
   - **`@swe` (`45%`):** Full-stack engineering + `DESIGN.md` + phase-gated `taste-frontend` (landing/hero) OR `impeccable-product` (complex apps/dashboards) -> `motion-craft` -> `browser-verify-cli` (`agent-browser` break-testing).
   - **`@harness` (`35%`):** Deterministic-before-LLM loops, `memory-reliability` (bi-temporal trust, dependency invalidation, SHA-256 anti-echo), `Promptfoo`/`Inspect AI` golden evals, `mcp-builder` (`< 25` tools), `skill-creator`.
   - **`@ds` (`20%`):** Local-first `uv` + DuckDB/`marimo`/MLflow, DS-STAR + AIDE tree-search, `ds-repro-guard` (split-first zero leakage, 2x bit-identical SHA-256, counterfactual leakage check).
   - Map Cursor idioms via `~/Projects/github/npcmaul/agent-stack/pstack/docs/harness/antigravity.md`.

## 2. Verification-First, Read-Tax Hygiene & Hard Constraints

- **Design Constitution:** Every UI-facing repo MUST maintain root `DESIGN.md` (`<= 120` lines: YAML tokens, Design Genre, Taste Dials, 6 Retention Hooks, edge-state/Undo rules) and read it before generating any screen.
- **Lean Technical Memory:** Keep `docs/ROADMAP.md` (`<= 60` lines) and `docs/FEATURE_MAP.md` indexed; archive `WEEDED` rows out of `handoff/GARDENING_QUEUE.md`; promote recurring patterns (`Count >= 2`) into strict lints/tests.
- **Atomic Slices (`<= 400` net logic LoC):** Split larger vertical slices into disjoint `.a` / `.b` waves; run `scripts/verify-hygiene.sh --base origin/main` before every handoff.
- **Handoff & Review Checklists (Non-Enforced):** `branch-handoff.schema.json` and `review.schema.json` are optional advisory checklists guiding `L2 -> L1` Evidence Bundles and `handoff/REVIEW.md`; they are NOT machine-enforced gates today (log real handoff friction under `[HANDOFF_FRICTION]` in `handoff/GARDENING_QUEUE.md`).
- **Real Automated Gates Today:** OpenBot cgroup (`MemoryHigh=9G`, `MemoryMax=11G`, `TasksMax=768`), `resource-guard.sh` at OpenBot boot, and Git `pre-commit` / `pre-push` hooks -> `scripts/verify-hygiene.sh`. Everything else (inter-bot `resource-guard.sh`, handoff completeness, `REVIEW.md`) depends on LLM prompt adherence + human Touchpoint 2 live smoke.

## 3. Hardware Envelope (`90%` Ceiling With Warnings) & Guardrails

- **90% Device Utilization (`resource-guard.sh`):** `< 80%` RAM (`< 12.2 GiB`): up to `2` concurrent disjoint L2 bots or subagents; `80-89%`: emit warning and throttle to `1`; `>= 90%` (`>= 13.8 GiB`): block heavy spawns to protect Omarchy/Hyprland.
- **Circuit Breaker (`MAX_RETRIES=3`):** Same premise `2x` -> `attack-the-premise`; same gate `3x` -> stop and escalate raw error evidence.
- **Anti-Cheating & Strict Sandbox:** Never skip/xfail tests, dilute assertions, add lint/type suppressions (`@ts-ignore`, `eslint-disable`, `# type: ignore`, `# noqa`), push `main` directly, edit `.github/workflows/`, or read/print `.env`/secrets/creds/`openbot.db`.
