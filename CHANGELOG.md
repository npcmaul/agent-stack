# Changelog

## Unreleased

- Refreshed the Visual Explainer figure set for v2.1.0: hero, five-layer architecture, sync and symmetry, hygiene and safety gates, and benchmark scoreboard now reflect the CI gate, `custom-skills/` layer, telemetry tools, project hooks (Feature Map, Gardening Queue, pre-commit), and the 5-suite / 20-check benchmark (20/24/16/25/15). README alt texts updated to match.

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
