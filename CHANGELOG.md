# Changelog

## 3.1.1 - 2026-12-22

- Switched all three Layer 2 autonomous branches (`@swe`, `@harness`, `@ds`) from `Claude 5.5` to **`gemini-pro-orchestrator` (`Orchestrator (Carbon)`)** (with `gemini-pro-orchestrator-neon` / `Orchestrator (Neon)` as heavy alternative) across `adapters/agy-openbot/bots.json`, `openbot/bots.json`, `adapters/hermes/profiles/{swe,harness,ds}/config.prototype.yaml`, `config/GLOBAL_AGENTS.md`, `core/prompts/*.md`, `core/contracts/*`, `scripts/smoke-test-benchmark.sh`, `scripts/eval-sandbox.sh`, and all repository documentation.
- Restored full **GitHub Repository Documentation Standard** structure (`docs/PERSONAL_PREFERENCES.md` Section 3) across `README.md`, `ARCHITECTURE.md`, and refreshed v3.1 dark-theme Visual Explainer SVGs (`docs/assets/hero-hybrid-2layer-stack.svg`, `docs/assets/end-to-end-workflow.svg`, `docs/assets/benchmark-scoreboard.svg`).
- Replaced the legacy v2.2.1 `docs/PSTACK_WORKFLOW_GUIDEBOOK.md` with the comprehensive Indonesian v3.1.1 operational guidebook [`docs/GUIDEBOOK.md`](docs/GUIDEBOOK.md) covering empirical benchmark rationale, 3-mode comparison, 8-stage end-to-end customer journey, full `33`-skill catalog, `DESIGN.md` craft, `90%` hardware guard, Hermes graduation roadmap, `7` honest residual gaps, and `20` anti-critique QnAs.
- Aligned enforcement honesty across all docs, contracts, prompts, skills, and SVGs: explicitly downgraded `branch-handoff.schema.json` and `review.schema.json` to optional **non-enforced advisory checklists**, fixed `TasksMax` doc drift (`512` -> `768` matching `adapters/agy-openbot/openbot-sandbox`), and documented the canonical `Alternatif` -> `Opsi 3` evolution path, accepted initial-workflow trade-offs, `[HANDOFF_FRICTION]` logging, and explicit graduation triggers in [`docs/WORKFLOW_STANDARD.md`](docs/WORKFLOW_STANDARD.md).
- Fixed Git worktree hook installation in `scripts/init-workspace.sh` (`--git-dir` -> `--git-common-dir`, verified via new worktree negative test in `scripts/smoke-test-benchmark.sh`), set OpenBot default concurrency policy to **sequential (`1` L2 bot) + Pola A** (merge Wave 1 to `main` before Wave 2), and added manual `git worktree` exception, evidence-based suspension, and `[SERIAL_BOTTLENECK]` graduation criteria in [`docs/WORKFLOW_STANDARD.md §3.4`](docs/WORKFLOW_STANDARD.md).
- Replaced overclaimed `"Independent Fresh-Context Audit"` labels with **L2-Isolated Verification-First Review** across all active docs, prompts, contracts, `eval-sandbox.sh`, and SVGs; added risk-tiered audit policy + `[AUDIT_FRICTION]` calibration triggers (`docs/WORKFLOW_STANDARD.md` §3.5), created [`core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md`](core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md), and labeled `invoke_subagent` `INCONCLUSIVE` in OpenBot GUI (setting new thread as official fresh-context path).
- Closed Ronde 2 adversarial audit gaps: defined the explicit Tier 2 `NEEDS_FIX` state machine (Thread A pre-check & L2 fixes, Thread B reuse with delta diff + full gates, Thread C only on `> 200` LoC redesign, honest `+2` thread switches / `+1-2m` per retry, headless `agy -p` escape trigger at `[AUDIT_FRICTION] >= 2`), fixed the Tier 3 detached worktree vs. `handoff/REVIEW.md` contradiction (emit to stdout/`/tmp/` -> verify clean main checkout -> remove worktree -> copy to `handoff/REVIEW.md`), and aligned `resource-guard.sh` swap threshold wording to `>= 60%`.
- Closed adversarial audit contract and policy gaps: replaced post-build brief paraphrasing in [`core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md`](core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md) with a zero-prose raw pointer listing fixed per-stack mandatory deterministic gates (additive-only) and honest tiered Touchpoint 2 human budgets (`30-60s` Tier 1, `~2-3m` Tier 2, `~5-10m` Tier 3 + 1-sentence human worst-case fear); banned `second-brain` while allowing code-only `graphify` queries in Tier 2/3 with mandatory logging in `handoff/REVIEW.md` (`graphify_queries_used` in `review.schema.json`); added explicit `read_file` paths for the `16` vendored `pstack` skills in `config/GLOBAL_AGENTS.md` + relevant role prompts (`orchestrator.md`, `ds.md`, all `<= 2000` chars); and documented deferred `agent-roles.json` (`profile=all`) as soft-enforcement debt with explicit `[SKILL_SCOPE_DRIFT]` resolution triggers.
- Closed audit follow-up gaps on `2fcbb04`: fixed §3.5 observable `[AUDIT_FRICTION]` calibration triggers + aligned audit metadata to advisory (§3.1), added `audit_mode` enum to non-enforced `core/contracts/review.schema.json`, wired `handoff/FALSIFICATION_BRIEF.md` scaffolding in `scripts/init-workspace.sh` + `smoke-test-benchmark.sh` (zero absolute paths in template), mandated disposable detached worktree + clean main-checkout check for Tier 3 CLI audits, and prohibited Tier 2/3 `second-brain`/`graphify` slice queries (logging violations in `handoff/REVIEW.md`).

## 3.1.0 - 2026-12-22

- Upgraded architecture to an empirically benchmarked **Hybrid Physical 2-Layer 4-Bot Topology** (`@orchestrator` on `gemini-4-neon-xhigh` as sole user point of contact & Verification-First gate; `@swe` `45%`, `@harness` `35%`, and `@ds` `20%` executing directly in single context by default, with `<= 2` conditional disjoint subagents gated by `scripts/resource-guard.sh`).
- Converged `agent-stack` (`adapters/agy-openbot/`) and future Hermes Agent `v1.0.2+` migration (`adapters/hermes/`) over one 100% harness-agnostic `core/` (`rules/`, `prompts/`, `skills/`, `contracts/`, `stacks/`), keeping vendored `pstack/` strictly untouched (`0` local edits).
- Curated `core/skills/manifest.json` down to **33 compact SkillsBench-compliant skills** (`16` verbatim high-ROI `pstack` skills + `17` compact `<= 180`-line domain skills across `l1/`, `swe/`, `harness/`, `ds/`, `shared` - a `74.4%` reduction from `129` installed skills) and added `--isolate-host-plugins` to `scripts/install.sh` to move bloated global `vercel-plugin` and `data-agent-kit-plugin` into opt-in `~/.gemini/config/plugins-disabled/`.
- Added full product, market-fit, design, motion, and anti-echo memory coverage from `principle.md`: root `DESIGN.md` contract (`core/contracts/DESIGN_TEMPLATE.md` with OKLCH tokens, 5 Design Genres, Taste Dials, 6 Behavioral Retention hooks, and break-testing), phase-gated `taste-frontend` (`Leonxlnx/taste-skill`) / `impeccable-product` (`pbakaus/impeccable`) / `motion-craft` (`emilkowalski/skills`) / `browser-verify-cli` (`vercel-labs/agent-browser`), Layer 1 `product-discovery`, `strategy-offer`, `fde-deploy`, `gtm-growth-loop`, and `@harness` `memory-reliability` (SHA-256 anti-echo fact fingerprints in `branch-handoff.schema.json`).
- Added `scripts/resource-guard.sh` (`< 80%` RAM: `2` disjoint jobs; `80-89%`: warn + throttle to `1`; `>= 90%`: block heavy spawns), raised OpenBot cgroup caps (`MemoryHigh=9G`, `MemoryMax=11G`) and Hermes Docker caps (`6144 MB`, `4` CPUs), expanded `init-workspace.sh --stack ts-react|python-harness|python-ds|hybrid`, upgraded `verify-hygiene.sh` to 6 checks, and updated `smoke-test-benchmark.sh` (`25` checks / `100` pts) and `.github/workflows/ci.yml`.

## 2.3.0 - 2026-12-13

- Added personal custom skill `custom-skills/slice-grill/SKILL.md` (`/slice-grill`), combining a silent `/reframe` + `/sharpen` pre-polish pass with `grilling`'s Design-Tree frontier format so every option meets a high real-world quality floor and replying `yes` selects proven real-world best references immediately.
- Integrated throwaway greenfield prototyping (`playbooks/prototype.md` + `principle-exhaust-the-design-space`) and interruptible slice roadmapping (`openbot/ROADMAP_TEMPLATE.md` via `playbooks/multi-phase-plan.md`, scaffolded automatically by `scripts/init-workspace.sh`) directly inside Alexandr Wang's 4-Step framework in `openbot/BRIEF_TEMPLATE.md` and `docs/WORKFLOW_STANDARD.md`.
- Shifted Solo Evidence delivery from the heavy external 15-minute GitHub PR merge ceremony to a **Seamless OpenBot 2-Touchpoint Loop** (`Pre-Slice /slice-grill` -> `@poteto` build + hygiene gate -> `@interrogator PASS` directly updating `docs/ROADMAP.md` & `docs/FEATURE_MAP.md` -> `1-Screen Evidence Report + 1-Click OpenBot Push` -> `Auto Next-Slice /slice-grill`) across `openbot/prompts/poteto.md` (valid YAML, `<= 2000` chars), `openbot/prompts/interrogator.md` (`<= 2000` chars), `openbot/WORKSPACE_AGENTS_TEMPLATE.md`, `docs/HUMAN_MERGE_GATE.md`, and `docs/OPENBOT_SETUP.md`.
- Updated `scripts/smoke-test-benchmark.sh` (`25` checks / `100` pts) to verify `custom-skills/slice-grill/SKILL.md` and `docs/ROADMAP.md` scaffolding end-to-end.

## 2.2.1 - 2026-12-08

- Embedded Lauren Tan's strict conversational discipline (`principle-attack-the-premise`, `principle-subtract-before-you-add`, Inverse Pyramid anti-meta-work, codebase vs `second-brain` memory boundary) into `config/GLOBAL_AGENTS.md` (`37` lines, `<= 60` budget) and `docs/PERSONAL_PREFERENCES.md`.
- Upgraded core CLIs to satisfy X1's agent-friendly CLI contract: added `--help` and `--dry-run` to `scripts/install.sh` and `scripts/init-workspace.sh`, and `--help` + machine-readable `--json` to `scripts/verify-hygiene.sh`.
- Added `DX Foundations & Deterministic Bootstrap` and `Gotchas & Error Recovery` sections to `openbot/FEATURE_MAP_TEMPLATE.md`.
- Expanded `scripts/smoke-test-benchmark.sh` to `24` checks (`100` pts) verifying zero-side-effect `--dry-run` and valid `--json` output, entering HARD FREEZE on `agent-stack` pending real application-repo execution.

## 2.2.0 - 2026-12-08

- Upgraded `scripts/verify-hygiene.sh` with actionable root-cause error messages and deterministic blocking of added lint/type suppressions (`@ts-ignore`, `@ts-expect-error`, `eslint-disable`, `# type: ignore`, `# noqa`, `#[allow(`) in code diffs (Lauren Tan V5 Inverse Pyramid).
- Added day-1 stack hard-constraint starters (`openbot/stacks/python/pyproject.toml` for strict `ruff`/`mypy`/`hypothesis`/`import-linter` and `openbot/stacks/ts/eslint.boundaries.mjs` for actionable `useEffect`/timer/boundary bans) wired via `scripts/init-workspace.sh <dir> --stack python|ts`.
- Upgraded `openbot/GARDENING_QUEUE_TEMPLATE.md` to the two-step `OPEN -> LINT_BLOCKED -> WEEDED` lifecycle so old anti-patterns are swept after blocking new ones.
- Updated `openbot/prompts/poteto.md` and `openbot/prompts/interrogator.md` to require Verification Artifact review first (runtime proof, property-based tests, `statechart`, or formal checks) and updated `docs/PSTACK_WORKFLOW_GUIDEBOOK.md` with V5's Inverse Pyramid and 4-Layer Verification model.
- Expanded `scripts/smoke-test-benchmark.sh` (`22` checks / `100` pts) and `.github/workflows/ci.yml` to verify actionable suppression blocking and `--stack python|ts` scaffolding end-to-end.
- Preserved refreshed Visual Explainer SVGs (`docs/assets/`) reflecting CI gate, `custom-skills/`, telemetry, hooks, and 5-suite scoreboard.

## 2.1.0 - 2026-12-08

- Added GitHub Actions CI workflow (`.github/workflows/ci.yml`) enforcing shell/Python/JSON syntax, `verify-hygiene.sh`, isolated CI `smoke-test-benchmark.sh`, `GLOBAL_AGENTS.md <= 60` lines, and zero personal path leaks on every push and PR.
- Upgraded `scripts/init-workspace.sh` to scaffold day-1 `docs/FEATURE_MAP.md` (`FEATURE_MAP_TEMPLATE.md`), `handoff/GARDENING_QUEUE.md` (`GARDENING_QUEUE_TEMPLATE.md`), and automatically install a managed Git `pre-commit` hygiene hook (`verify-hygiene.sh`).
- Encoded Trust Ladder Rung (`1-4`), Door Type (`Two-Way Door` vs `One-Way Door` human gate), Programmatic Verifiability, and Day-1 Greenfield Hard Constraints in `openbot/BRIEF_TEMPLATE.md`, `openbot/WORKSPACE_AGENTS_TEMPLATE.md`, and `docs/WORKFLOW_STANDARD.md`.
- Added `custom-skills/` ("your own set of knives") with collision-checked sync support in `scripts/install.sh`, keeping `pstack/` strictly unmodified.
- Added `scripts/mine-transcripts.py` (read-only, secret-redacting Antigravity `transcript.jsonl` failure miner) and `scripts/eval-sandbox.sh` (anti-bias neutrally named `/tmp/work-task-*` eval sandbox launcher).
- Added comprehensive `docs/PSTACK_WORKFLOW_GUIDEBOOK.md` covering the end-to-end customer journey, full catalogs (22 playbooks, 24 principles, 60 skills), Lauren Tan V1-V4 principles, residual gaps, and 18 anti-critique QnAs.
- Expanded `scripts/smoke-test-benchmark.sh` to 20 checks (`100` points) including E2E tests for Git `pre-commit` hook enforcement, `mine-transcripts.py` secret redaction, and `eval-sandbox.sh` neutral naming.
- Preserved Visual Explainer figure set (7 SVGs under `docs/assets/`) embedded across `README.md` and `ARCHITECTURE.md`.

## 2.0.0 - 2026-12-07

- Switched vendored upstream from `ahmedbenaw/pstack` (`0.15.2`, 47 skills) to [`backnotprop/pstack`](https://github.com/backnotprop/pstack) (60 skills + native `docs/harness/antigravity.md`).
- Simplified OpenBot roster from 4 bureaucratic bots to 2 bots aligned with Lauren Tan's real `pstack` design: `@poteto` (`claude-sonnet-5-5-high`) + `@interrogator` (`gemini-4-neon-xhigh`).
- Added single-track `config/GLOBAL_AGENTS.md` synced identically to Host `~/.gemini/AGENTS.md` and OpenBot Sandbox.
- Updated `config/pstack-models.md` to valid Antigravity `invoke_subagent` tiers (`inherit-parent`, `pro`, `flash`) and wired global `comment-sicko.md`.
- Updated `scripts/install.sh`, added `scripts/init-workspace.sh`, `scripts/verify-hygiene.sh`, `scripts/smoke-test-benchmark.sh`, and upgraded `README.md` + `ARCHITECTURE.md` to the GitHub documentation standard.

## 1.0.1 - 2026-12-06

- Updated `scripts/install.sh` to automatically symlink all `pstack` skills into per-agent OpenBot directories (`OpenBot/Agents/agent-*/.agents/skills/`).
- Documented OpenBot GUI vs CLI boundary and added `docs/PERSONAL_PREFERENCES.md`.

## 1.0.0 - 2026-12-06

- Initialized standalone `npcmaul/agent-stack` repository replacing legacy `npcmaul/dotfiles` agent workflow.
