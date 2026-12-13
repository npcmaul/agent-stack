# Workflow Standard (`agent-stack` v2.3.0)

This document defines the canonical engineering and agentic operating standard for `@npcmaul` starting December 2026.
It streamlines all `agy` sessions (Host and OpenBot Sandbox) into one single source of truth built on unmodified [`backnotprop/pstack`](https://github.com/backnotprop/pstack), `/slice-grill` (`/reframe` + `/sharpen` + Design-Tree grilling), Alexandr Wang's 4-Step framework with integrated throwaway prototyping, and a seamless Solo Evidence 2-Touchpoint OpenBot loop.

## 1. Two-Layer Separation of Concerns

All non-trivial work is split cleanly into two layers so product discovery and technical execution never fight each other.

### Layer 1: Strategic & Discovery Layer (Alexandr Wang 4-Step + Integrated Prototyping)

Before starting a new project or milestone, land a compact `handoff/BRIEF.md` (`<= 55` lines; archive finished milestones under `docs/archive/` so read-tax stays low).
Small local bug fixes (`< 30` min) may skip directly into `/poteto-mode`.

1. **One-Line Sanity Check:**
   - What are we building (1 sentence)?
   - What is the **real-world best reference** used as the default baseline?
   - What is the measurable outcome metric (baseline -> target) and explicit **kill criterion**?
2. **Alexandr Wang 4-Step (With Integrated Prototyping & Slice Roadmap):**
   - **Step 1 - Memo & Sharpened Grill:** Name 1 real user, set kill criteria, and run `/slice-grill` (which silently applies `/reframe` + `/sharpen` before presenting polished Design-Tree options with real-world best references as defaults).
   - **Step 2 - Fast PoC (Throwaway Prototype -> Slice Roadmap -> Walking Skeleton):**
     - For novel `0 -> 1` UX or behavioral forks with no clear precedent, run `pstack` `playbooks/prototype.md` + `principle-exhaust-the-design-space` (build 2-3 cheap throwaway variants behind one switcher in a scratch dir -> pick the feel/behavior -> discard scratch code).
     - Generate an interruptible slice sequence in `docs/ROADMAP.md` (`<= 60` lines, via `playbooks/multi-phase-plan.md`) so the operator knows every upcoming slice and can interrupt or inject new ideas cleanly between slices.
     - Build 1 thin end-to-end **Walking Skeleton** (boundaries + shared contract tests + CI + hygiene hooks).
   - **Step 3 - Harden:** Execute slice-by-slice (`<= 400` net logic LoC; split large vertical slices into `.a` backend and `.b` frontend), promote recurring `GARDENING_QUEUE.md` findings (`Count >= 2`) into real lint/contract tests, and archive `WEEDED` rows out of active context.
   - **Step 4 - Make It Memorable:** Refine UX feel, latency, and polish.
3. **Health Scorecard (Gates A-H):**
   - Any `RED` gate forces overall `RED`.
   - Solo Evidence / PoC minimum: Gates A, B, C `GREEN` (Gates D-H apply only to paid/team production systems).

### Layer 2: Technical Execution Layer (Unmodified `backnotprop/pstack` + `/slice-grill`)

Once inside a repository, execution follows unmodified [`backnotprop/pstack`](https://github.com/backnotprop/pstack) vendored verbatim under `pstack/` plus personal `custom-skills/slice-grill/`:

- **Pre-Slice Touchpoint (`/slice-grill`):** Before coding each `TODO` slice in `docs/ROADMAP.md`, `@poteto` runs 1 compact frontier round (2-4 questions) where every option is pre-polished via `/reframe` + `/sharpen` (zero strawmen; real-world best reference is the default `➡️`).
  The operator replies **`yes`** to move fast, overrides specific picks (`Q1: B`), or interrupts with a new idea to update `docs/ROADMAP.md`.
- **60 Skills & 24 Principles:** `/poteto-mode` routes every slice cleanly through `/how`, `/why`, `/blast-radius`, `/architect`, `/tdd`, `/correct`, `/statechart`, `/create-verification-skill`, `/interrogate`, `/no-comments`, and `/unslop`.
- **Verification-First & Lean Context:** Keep `docs/FEATURE_MAP.md` indexed (concise top-level map + on-demand module notes) and archive `WEEDED` rows from `handoff/GARDENING_QUEUE.md` so every slice starts with minimal context read-tax.
- **Hard Enforcement > Soft Rules:** Primary defense is deterministic CI (`.github/workflows/ci.yml`), strict types/linters, shared contract tests, and managed Git `pre-commit` + `pre-push` hygiene hooks (`scripts/init-workspace.sh`).
- **Own Set of Knives:** Author personal skills under `custom-skills/` (never editing `pstack/`) and validate skill edits inside `scripts/eval-sandbox.sh`.

## 2. Seamless OpenBot 2-Touchpoint Loop (Solo Evidence Mode - Default)

For solo evidence-building projects (no team, no paid production SLA), heavy external GitHub PR ceremonies are retired in favor of a **2-Touchpoint Loop inside OpenBot**:

1. **Touchpoint 1 - Pre-Slice `/slice-grill` (Design Control, 1-2 min):** Operator replies `yes` (real-world defaults), overrides preferences, or interrupts `docs/ROADMAP.md`.
2. **Autonomous Build & Cross-Family Audit:** `@poteto` builds on `feat/<slice>` (`<= 400` LoC), proves behavior on the live artifact, runs `verify-hygiene.sh --base origin/main`, and hands off to `@interrogator` (`gemini-4-neon-xhigh`, fresh context).
   On `PASS`, `@interrogator` writes `handoff/REVIEW.md` (with 1-line Top Finding Fixed), updates `PASS` directly in `docs/ROADMAP.md` and `docs/FEATURE_MAP.md`, and mentions `@poteto`.
3. **Touchpoint 2 - 1-Screen Evidence Report + 1-Click OpenBot Push (30-60 sec):** `@poteto` displays a single-screen report (diff stat, top `@interrogator` finding fixed, live smoke/URL/screenshot) and requests **1-Click Push approval** in OpenBot.
   Once clicked, `@poteto` pushes `feat/<slice>` (and in Solo Evidence Mode with `gh` PAT, opens + squash-merges the PR cleanly and pulls `main`), then **immediately opens `/slice-grill` for the next `TODO` slice in `docs/ROADMAP.md`**.

## 3. Single-Track Streamlined Layers (`install.sh`)

- **Layer 0 (Runtime):** `agy` (`antigravity-cli`) via `mise` + `openbot-sandbox` (`systemd-run` 6 GiB cap) + GitHub Actions CI.
- **Layer 1 (Global Rules):** [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md) synced identically to `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md`.
- **Layer 2 (Skills, Subagents & Model Tiers):** `60` unmodified `pstack` skills + `custom-skills/` (`slice-grill`) + `comment-sicko` agent + Antigravity tier config ([config/pstack-models.md](../config/pstack-models.md)) synced identically to host, sandbox, and per-agent OpenBot dirs.
- **Layer 3 (Tools, Plugins & Telemetry):** Always-on MCP (`second-brain`, `graphify`), host plugins, `scripts/mine-transcripts.py`, and `scripts/eval-sandbox.sh`.
- **Layer 4 (Project Contract & Hard Hooks):** `<project>/AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, optional `--stack python|ts` hard-check starter, and managed Git `pre-commit` + `pre-push` hygiene hooks via `scripts/init-workspace.sh`.

## 4. Host Guardrails & Non-Negotiable Invariants

- **Hardware Ceiling (Omarchy Linux, 15 GiB RAM, RTX 2050 4 GB VRAM):** enforce sequential turn-taking across OpenBot bots so at most 1 heavy build/test runner executes at a time.
- **Circuit Breaker (`MAX_RETRIES=3`):** apply `principle-attack-the-premise` after 2 failures on the same premise; stop after 3 consecutive failures on the same gate and escalate raw error evidence.
- **Deterministic Hygiene Gate:** enforced via Git `pre-commit` / `pre-push` hooks and explicit `scripts/verify-hygiene.sh --base origin/main` runs before review handoff.
- **Strict Sandbox & Secret Hygiene:** never read, print, or commit `.env` secrets, private keys, credentials, or session DBs; never edit `.github/workflows/` or push directly to `main`.
