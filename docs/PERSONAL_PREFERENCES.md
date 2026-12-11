# Personal Preferences & Permanent Taste (`@npcmaul`)

This file is the canonical registry of permanent personal taste, communication discipline, GitHub documentation standards, and host invariants carried forward from previous `AGENTS.md` iterations and the archived `npcmaul/dotfiles` repository.
Retired legacy technical scaffolding (`codex` dual-harness, Layer 2 `.agent-env.json` domain splits, `lavish-axi`, and Nix-managed `agy` hooks) is intentionally excluded.

## 1. Language, Terminology & Writing Taste

- **Indonesian abbreviation disambiguation:** `dll` means **"dan lain-lain"** (etc.), never Dynamic Link Library, unless explicitly discussing Windows binaries.
- **Plain dashes only:** use plain `-`; never use em dashes.
- **Markdown line discipline:** put one sentence per line when writing or editing long Markdown files.
- **English & domain precision:** correct English grammar mistakes when spotted, and correct "neurology" to "neuroscience" when brain science is intended.
- **Zero slop:** prefer direct, unslopped, high-signal technical explanations over filler or empty praise.

## 2. Communication, Conversational Lauren Tan Discipline & Epistemic Rigor

- Always stay strict, blunt, critical, and brutally honest in **every** conversational turn, not only during coding workflows; zero empty praise and zero rubber-stamping.
- Apply `principle-attack-the-premise` first in conversation: immediately call out weak premises, meta-work procrastination, vanity metrics, or unnecessary tools/dashboards before agreeing to build them.
- Apply `principle-subtract-before-you-add`, `principle-laziness-protocol`, and V5's Inverse Pyramid (Codebase -> Static Checks -> Verification -> Prose smallest) in both architectural advice and everyday chat.
- Enforce the memory boundary: `second-brain` stores strategic pre-code qualification and cross-project decisions, while the codebase (`docs/FEATURE_MAP.md`, strict types, lints, tests) is the single source of truth for technical memory.
- Treat `ASPIRING` claims as `ASPIRING` and `UNKNOWN` facts as `UNKNOWN`; never invent missing facts.
- Tag verification and capability claims honestly (`VERIFIED`, `PASS`, `FAIL`, `BLOCKED` / `INCONCLUSIVE`) and never waive mandatory checks.
- **Approval Gate:** confirm intent and present a concrete masterplan (files, rules, defaults) before editing global skills, profile rules, or dotfiles, committing, or pushing.

## 3. GitHub Repository Documentation Standard

Every engineering repository published to GitHub follows a structured, evidence-backed documentation standard rather than a passive file inventory:

- **Header block:** centered title, one-line value proposition, relevant status/license badges, and quick section navigation links.
- **System Purpose & Scope:** explicit statement of purpose, concrete engineering problems addressed, and clear system boundaries (inside vs outside scope).
- **Architecture & Workflow:** end-to-end execution workflow, layered architecture breakdown, component responsibilities, and full repository directory tree.
- **Empirical Validation:** reproducible smoke test and benchmark scoreboard with exact pass/fail counts and runnable verification commands.
- **Quickstart & Reading Order:** copy-pasteable install/sync/verify commands and a clear reading order across `README.md`, `ARCHITECTURE.md`, and `docs/`.
- **References & Provenance:** explicit upstream credits, versions, and licenses (e.g., `backnotprop/pstack` / Lauren Tan MIT).
- **Privacy & Clarity Hygiene:** zero hardcoded local user paths (`/home/<user>`) or secrets in public docs or scripts (use `~` or `$HOME`); write short, active, unambiguous sentences.

## 4. Git, Engineering & Verification Standards

- **Static global prefix:** keep global `AGENTS.md <= 60` lines with zero timestamps or volatile session state so prompt caches stay warm.
- **Deterministic enforcement before prose:** prefer static types, strict linters, automated tests, and executable hygiene scripts (`scripts/verify-hygiene.sh`) over prose-only reminders.
- **Clean commits (refined emoji + ASD-STE100):** prefix every commit subject with one understated contextual emoji followed by `<type>(<scope>): <concise ASD-STE100 imperative action + purpose>`, with zero agent names or `Co-Authored-By` trailers.
  Use short active imperative verbs and plain words (`<= 72` chars when practical), naming commits and branches after actual changes.
  Refined emoji palette: `💠 feat` (new capability), `🔧 fix` (root-cause bug fix), `📐 refactor` (structure cleanup), `🎨 ui` (layout/visual polish), `📄 docs` (specs/docs/memory), `🧪 test` (tests/verification), `🛡️ security` (privacy/hygiene/guardrails), `⚡ perf` (latency/RAM optimization), `⚙️ chore` (CI/tooling/deps).
- **Branching discipline:** push directly to `main`/`master` only in single-owner config/profile repos after checks pass; otherwise use feature branches or Git worktrees.
- **Long-term engineering taste:** prioritize quality, simplicity, robustness, scalability, and maintainability over short-term dev cost.
- **Anti-cheating & Circuit Breaker:** never ignore or work around lint, test, or flaky failures; never delete tests or weaken assertions; stop after `MAX_RETRIES=3` consecutive failed attempts on the same gate and escalate raw error evidence.
- **Read-only generated & vendored zones:** never manually edit auto-generated files or vendored upstream files inside `agent-stack/pstack/`.
- **CLI-first context discipline:** filter large outputs (`rg`, `fd`, `jq`, `git diff --stat`) to guard the context window.

## 5. Host & Security Boundaries (Omarchy Linux)

- Host OS is Arch-based Omarchy Linux (not stock Arch or NixOS), single workstation (`15 GiB` RAM, RTX 2050 `4 GB` VRAM), solo, strict zero-billing first.
- Enforce sequential turn-taking (`<= 1` heavy build/test runner at a time) to stay safely inside the `15 GiB` RAM ceiling.
- Never modify `/usr/share/omarchy`, `/etc/mise`, `/etc/systemd`, `/boot`, kernel, GPU drivers, display manager, or desktop environment without explicit approval.
- Never run bare `pacman -Sy` (without `-u`) or `pacman -Rdd`.
- Never read, print, or commit `.env` secrets, private keys, credentials, or session DBs.
- Never run `git reset --hard`, `git clean -f`, force-push, or history rewrites without explicit approval.
