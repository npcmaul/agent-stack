# Workflow Standard (`agent-stack` v1.0.0)

This document defines the canonical engineering and agentic operating standard for `@npcmaul` starting December 2026.
It fully replaces the legacy `npcmaul/dotfiles` workflow (2-role `agy` + `codex`, Layer 1/Layer 2 domain split, and `lavish-axi`).

## 1. Two-Layer Separation of Concerns

All non-trivial work is split cleanly into two strict layers so business qualification and technical execution never fight each other.

### Layer 1: Strategic & Brainstorming Layer (Pre-Execution, in `second-brain`)

Before opening a code repository or spawning build bots, every project must pass qualification in `~/Projects/second-brain`:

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
   - **Production:** all 8 Gates A-H must be `GREEN` (Impact, Data, QA/Evals, Safety/Security, Day-2 Ops, Buy vs Build, Unit Economics, Vendor Volatility).

Once qualified, the Strategic Layer outputs a concrete scope brief (user, problem, success metric, kill criterion, slice goal) that hands off directly into Layer 2.

### Layer 2: Technical Execution Layer (In-Repo, Unmodified `pstack`)

Once inside a repository, all engineering execution follows unmodified [`ahmedbenaw/pstack`](https://github.com/ahmedbenaw/pstack) v1.2.0 (MIT, Copyright Lauren Tan / `@poteto`) vendored verbatim under `pstack/`:

- **Entry point:** `/poteto-mode` routes every non-trivial task to one of 15 playbooks (`investigation`, `bug-fix`, `perf`, `runtime-forensics`, `trace-forensics`, `feature`, `refactoring`, `prototype`, `visual-parity`, `authoring-a-skill`, `eval`, `autonomous-run`, `session-pickup`, `pause-safely`, `multi-phase-plan`).
- **23 Engineering Principles:** indexed inline by `poteto-mode` and enforced across every slice (including `principle-prove-it-works`, `principle-fix-root-causes`, `principle-subtract-before-you-add`, `principle-boundary-discipline`, `principle-type-system-discipline`, `principle-guard-the-context-window`, `principle-encode-lessons-in-structure`).
- **Core Skills:** `/architect`, `/how`, `/why`, `/blast-radius`, `/tdd`, `/interrogate`, `/arena`, `/swarm`, `/create-verification-skill`, `/maintain-verification-skill`, `/show-me-your-work`, `/reflect`, `/unslop`, `/automate-me`, `/setup-pstack`.
- **Subagents:** `poteto-agent` and `comment-sicko`.
- **Invariant:** files inside `pstack/` are NEVER modified locally so upstream updates merge cleanly.

## 2. Runtime Standard: 100% `agy` Multi-Bot + OpenBot

- **Single CLI runtime:** `agy` (`antigravity-cli`) only.
- **`codex` is retired:** no Codex CLI, no `.codex-plugin`, and no paid external API billing.
- **Cross-family model diversity inside `agy`:** configured in [config/pstack-models.md](../config/pstack-models.md) and synced to `~/.pstack/models.md` using verified `agy models` slugs (`Gemini 4` family + `Claude 5.5` family).
- **4 Standard OpenBot Roles** (defined in [openbot/bots.json](../openbot/bots.json)):
  1. `@pstack-orchestrator` (`gemini-pro-orchestrator-neon`): converts Strategic Layer handoffs into `/poteto-mode` runs and enforces sequential turn-taking.
  2. `@pstack-architect` (`claude-opus-5-5-high`): runs `/architect`, `/how`, `/why`, `/blast-radius`, and writes `handoff/TASK_PROMPT.md`.
  3. `@pstack-builder` (`claude-sonnet-5-5-high`): executes `/poteto-mode` + `/tdd` + runtime verification and writes `handoff/BUILD_REPORT.md`.
  4. `@pstack-reviewer` (`gemini-4-neon-xhigh`): performs fresh-context cross-family `/interrogate` + `comment-sicko` audits and writes `PASS` or `NEEDS_FIX` to `handoff/VALIDATION_REPORT.md`.

## 3. Host Guardrails & Non-Negotiable Invariants

- **Hardware Ceiling (Omarchy Linux, 15 GiB RAM, RTX 2050 4 GB VRAM):** enforce sequential turn-taking across OpenBot bots so at most 1 heavy build/test runner executes at a time.
- **Circuit Breaker (`MAX_RETRIES=3`):** stop after 3 consecutive failures on the same gate and escalate raw error evidence to the human.
- **Anti-Cheating:** never delete tests, inject skip/xfail markers, dilute assertions, or declare completion without fresh runtime evidence.
- **Strict Sandbox & Secret Hygiene:** OpenBot operates strictly inside `~/Work/openbot-sandbox`; never read, print, or commit `.env` secrets, private keys, or credentials.
- **Repository Decoupling:** `agent-stack` (execution stack), `second-brain-engine` (public MCP/search engine), and `second-brain` (private vault) remain strictly decoupled; legacy `npcmaul/dotfiles` stays archived untouched.
