# Workflow Standard (`agent-stack` v2.2.1)

This document defines the canonical engineering and agentic operating standard for `@npcmaul` starting December 2026.
It streamlines all `agy` sessions (Host and OpenBot Sandbox) into one single source of truth built on unmodified [`backnotprop/pstack`](https://github.com/backnotprop/pstack) plus Lauren Tan's verified engineering-environment principles (Trust Ladder, Verification-First, Hard Enforcement > Soft Rules, Anti-Bias Evals, and One-Way Door boundaries).

## 1. Two-Layer Separation of Concerns

All non-trivial work is split cleanly into two strict layers so business qualification and technical execution never fight each other.

### Layer 1: Strategic & Qualification Layer (Pre-Execution, in `second-brain`)

Before opening a code repository or starting major feature work, qualify the project in `~/Projects/second-brain` and land a crisp `handoff/BRIEF.md` (small local bug fixes `< 30` min may skip straight into `/poteto-mode`):

1. **One-Line Sanity Check:**
   - What are we building (1 sentence)?
   - What decision or workflow changes if it succeeds?
   - What is the measurable outcome metric (baseline -> target) and explicit **kill criterion**?
2. **Trust Ladder, Door Type & Programmatic Verifiability:**
   - **Trust Ladder Rung:** declare the project's earned rung (`Rung 1` In-the-Loop -> `Rung 2` Local Verification + Feature Map -> `Rung 3` Hard CI + Anti-Bias Evals -> `Rung 4` Overnight + Daily Sampling). Never jump rungs before verification earns trust.
   - **Door Type:** classify as `Two-Way Door` (cheaply reversible, including pushing a verified feature branch `feat/<slice>` and opening a PR after `@interrogator PASS`) or `One-Way Door` (irreversible/high-stakes: merging to protected `main`, pushing directly to `main`, editing CI workflows, data drops, billing, auth, production deploys). **Hard rule:** `One-Way Door` changes always require explicit human approval and never auto-merge.
   - **Programmatic Verifiability:** declare `High` (CLI/tests/live app/formal proof) vs `Low` (human judgment required).
3. **Alexandr Wang 4-Step Framework & Health Scorecard (Gates A-H):**
   - **Wang 4-Step:** Memo (1 real user) -> Fast PoC -> Harden (`launch-blocking` vs `good-enough`) -> Make It Memorable.
   - **Scorecard:** Any `RED` gate forces overall `RED`. PoC minimum: Gates A, B, C + Block 1 `GREEN`. Production: all A-H `GREEN`.

### Layer 2: Technical Execution Layer (In-Repo, Unmodified `backnotprop/pstack` + Hard Constraints)

Once inside a repository, all engineering execution follows unmodified [`backnotprop/pstack`](https://github.com/backnotprop/pstack) vendored verbatim under `pstack/`, reinforced by deterministic environment engineering:

- **Entry point:** `/poteto-mode` routes every non-trivial task to 1 of 22 playbooks, with `/poteto-help` for navigation.
- **60 Skills & 24 Principles:** including `architect`, `how`, `why`, `blast-radius`, `tdd`, `correct`, `statechart`, `create-verification-skill`, `create-formal-verification-skill`, `interrogate`, `arena`, `swarm`, `no-comments`, `show-me-your-work`, `reflect`, `unslop`, and `benchmark-checklist`.
- **Verification-First ("Stop Being the Meat Proxy"):** populate `docs/FEATURE_MAP.md` and generate project-local verification skills so agents verify directly on the live app or CLI.
- **Hard Enforcement > Soft Rules:** `AGENTS.md` and skills are secondary soft layers; primary defense is red CI (`.github/workflows/ci.yml`), strict types/linters, Git `pre-commit` hygiene hooks (`scripts/init-workspace.sh`), and Atomic PRs.
- **Pattern Buffer Queue ("Codebase Gardening"):** log repeated anti-patterns from `@interrogator` or daily sampling in `handoff/GARDENING_QUEUE.md`; promote any pattern with count `>= 2` into a lint/CI rule.
- **Own Set of Knives + Anti-Bias Evals:** mine real failures with `scripts/mine-transcripts.py`, author personal skills under `custom-skills/` (never modifying `pstack/`), and test skill edits in neutrally named sandboxes (`scripts/eval-sandbox.sh`) graded by a cross-family judge.

## 2. Single-Track Streamlined Layers (`install.sh`)

- **Layer 0 (Runtime):** `agy` (`antigravity-cli`) via `mise` + `openbot-sandbox` (`systemd-run` 6 GiB cap) + GitHub Actions CI.
- **Layer 1 (Global Rules):** [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md) synced identically to `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md`.
- **Layer 2 (Skills, Subagents & Model Tiers):** `60` unmodified `pstack` skills + `custom-skills/` + `comment-sicko` agent + Antigravity tier config ([config/pstack-models.md](../config/pstack-models.md)) synced identically to host and sandbox.
- **Layer 3 (Tools, Plugins & Telemetry):** Always-on MCP (`second-brain`, `graphify`), host plugins (`~/.gemini/config/plugins/`), `scripts/mine-transcripts.py`, and `scripts/eval-sandbox.sh`.
- **Layer 4 (Project Contract & Hard Hooks):** `<project>/AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, optional `--stack python|ts` hard-check starter, and managed Git `pre-commit` hygiene hook via `scripts/init-workspace.sh`.

## 3. Runtime Standard: 100% `agy` + 2-Bot OpenBot

- **Single CLI runtime:** `agy` only (`codex` retired; zero paid external API billing).
- **2 Standard OpenBot Roles** (defined in [openbot/bots.json](../openbot/bots.json)):
  1. `@poteto` (`claude-sonnet-5-5-high`, or `claude-opus-5-5-high` for heavy design): owns the continuous `/poteto-mode` engineering loop on a feature branch (`feat/<slice>`, target `<= 400` net logic LoC) from investigation to live runtime proof, then pushes the branch, opens a PR via `.github/PULL_REQUEST_TEMPLATE.md`, and watches CI (`gh run watch`) after `@interrogator PASS` (via repo-scoped PAT; human completes [HUMAN_MERGE_GATE.md](HUMAN_MERGE_GATE.md) before merging to protected `main`).
  2. `@interrogator` (`gemini-4-neon-xhigh`): fresh-context cross-family adversarial reviewer running `/interrogate`, `/blast-radius`, `/correct`, `comment-sicko`, and `/unslop`, emitting `PASS` or `NEEDS_FIX` to `handoff/REVIEW.md`.

## 4. Host Guardrails & Non-Negotiable Invariants

- **Hardware Ceiling (Omarchy Linux, 15 GiB RAM, RTX 2050 4 GB VRAM):** enforce sequential turn-taking across OpenBot bots so at most 1 heavy build/test runner executes at a time.
- **Circuit Breaker (`MAX_RETRIES=3`):** apply `principle-attack-the-premise` after 2 failures on the same premise; stop after 3 consecutive failures on the same gate and escalate raw error evidence.
- **Deterministic Hygiene Gate:** enforced via Git `pre-commit` hook and explicit `scripts/verify-hygiene.sh` runs before review handoff.
- **Strict Sandbox & Secret Hygiene:** never read, print, or commit `.env` secrets, private keys, credentials, or session DBs.
