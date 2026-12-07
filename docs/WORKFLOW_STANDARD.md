# Workflow Standard (`agent-stack` v2.0.0)

This document defines the canonical engineering and agentic operating standard for `@npcmaul` starting December 2026.
It streamlines all `agy` sessions (Host and OpenBot Sandbox) into one single source of truth built on unmodified [`backnotprop/pstack`](https://github.com/backnotprop/pstack).

## 1. Two-Layer Separation of Concerns

All non-trivial work is split cleanly into two strict layers so business qualification and technical execution never fight each other.

### Layer 1: Strategic & Brainstorming Layer (Pre-Execution, in `second-brain`)

Before opening a code repository or starting implementation, every project must pass qualification in `~/Projects/second-brain` and land a crisp `handoff/BRIEF.md`:

1. **One-Line Sanity Check:**
   - What are we building (1 sentence)?
   - What decision or workflow changes if it succeeds?
   - What is the measurable outcome metric (baseline, target) and explicit **kill criterion**?
2. **Alexandr Wang 4-Step Framework:**
   - **Step 1 - Write the Memo:** 1 page, 6 questions, name at least 1 real user (stop if none).
   - **Step 2 - Build the PoC Fast:** cut timeline 75%; prove feasibility in 1-2 weeks.
   - **Step 3 - Harden It:** spreadsheet of 5-10 behaviors with `launch-blocking` vs `good-enough` thresholds; drop ~80% unreliable AI features.
   - **Step 4 - Make It Memorable:** shrink time-to-magic; output must be shareable and evidence-grade.
3. **AI Project Health Scorecard (Gates A-H):**
   - Any `RED` gate forces overall `RED` (never average out).
   - **PoC minimum:** pass Gates A (Impact & Adoption), B (Data & Governance), C (QA/Evals), and Block 1 (Business Qualification).
   - **Production:** all 8 Gates A-H must be `GREEN`.

### Layer 2: Technical Execution Layer (In-Repo, Unmodified `backnotprop/pstack`)

Once inside a repository, all engineering execution follows unmodified [`backnotprop/pstack`](https://github.com/backnotprop/pstack) vendored verbatim under `pstack/`:

- **Entry point:** `/poteto-mode` routes every non-trivial task to the matching playbook, with `/poteto-help` for navigation.
- **60 Skills & 24 Principles:** including `architect`, `how`, `why`, `blast-radius`, `tdd`, `correct`, `statechart`, `create-verification-skill`, `create-formal-verification-skill`, `interrogate`, `arena`, `swarm`, `no-comments`, `show-me-your-work`, `reflect`, `unslop`, and `benchmark-checklist`.
- **Official Antigravity Adapter:** `pstack/docs/harness/antigravity.md` maps Cursor idioms (`Task`, `AskQuestion`, `readonly`, model tiers, `comment-sicko`, transcripts) natively to `agy`.
- **Invariant:** files inside `pstack/` are NEVER modified locally so upstream syncs drop in cleanly.

## 2. Single-Track Streamlined Layers (`install.sh`)

- **Layer 0 (Runtime):** `agy` (`antigravity-cli`) via `mise` + `openbot-sandbox` (`systemd-run` 6 GiB cap).
- **Layer 1 (Global Rules):** [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md) synced identically to `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md`.
- **Layer 2 (Core Skills, Agents & Models):** 60 `pstack` skills + `comment-sicko` agent + Antigravity tier config ([config/pstack-models.md](../config/pstack-models.md)) synced identically to host and sandbox.
- **Layer 3 (Tools & Plugins):** Always-on MCP (`second-brain`, `graphify`) and host plugins (`~/.gemini/config/plugins/`).
- **Layer 4 (Project Contract):** `<project>/AGENTS.md` + `handoff/BRIEF.md` scaffolded via `scripts/init-workspace.sh`.

## 3. Runtime Standard: 100% `agy` + 2-Bot OpenBot

- **Single CLI runtime:** `agy` only (`codex` retired; zero paid external API billing).
- **2 Standard OpenBot Roles** (defined in [openbot/bots.json](../openbot/bots.json)):
  1. `@poteto` (`claude-sonnet-5-5-high`, or `claude-opus-5-5-high` for heavy design): owns the continuous `/poteto-mode` engineering loop from investigation to runtime proof.
  2. `@interrogator` (`gemini-4-neon-xhigh`): fresh-context cross-family adversarial reviewer running `/interrogate`, `/blast-radius`, `/correct`, `comment-sicko`, and `/unslop`, emitting `PASS` or `NEEDS_FIX` to `handoff/REVIEW.md`.

## 4. Host Guardrails & Non-Negotiable Invariants

- **Hardware Ceiling (Omarchy Linux, 15 GiB RAM, RTX 2050 4 GB VRAM):** enforce sequential turn-taking across OpenBot bots so at most 1 heavy build/test runner executes at a time.
- **Circuit Breaker (`MAX_RETRIES=3`):** stop after 3 consecutive failures on the same gate and escalate raw error evidence.
- **Deterministic Hygiene Gate:** run `scripts/verify-hygiene.sh` before review handoff to catch test deletions, skip/xfail injections, assertion dilution, and staged secret leaks.
- **Strict Sandbox & Secret Hygiene:** never read, print, or commit `.env` secrets, private keys, credentials, or session DBs.
