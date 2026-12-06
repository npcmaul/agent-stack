# agent-stack

Personal agentic execution stack built on unmodified [`ahmedbenaw/pstack`](https://github.com/ahmedbenaw/pstack) (v1.2.0, MIT, Copyright Lauren Tan / `@poteto`), 100% `agy` multi-model bots, and OpenBot sandbox orchestration.

This repository replaces the legacy `npcmaul/dotfiles` agent workflow without modifying or deleting the archived `dotfiles` repository.

## Architecture: Two Strict Layers

1. **Strategic Layer (Pre-Execution, in `second-brain`):**
   - One-Line Sanity Check (what we build, decision/workflow changed, measurable outcome metric, explicit kill criterion).
   - Alexandr Wang 4-Step Framework (Memo -> Fast PoC -> Harden -> Make It Memorable).
   - AI Project Health Scorecard Gates A-H.
   - Output of this layer hands off directly into `pstack`.
2. **Technical Execution Layer (This Repo, Unmodified `pstack`):**
   - `pstack/` contains verbatim `ahmedbenaw/pstack` v1.2.0 (47 skills, 23 principles, `poteto-agent`, `comment-sicko`, `hookify/` guards).
   - Never modify files inside `pstack/`; upstream updates drop in cleanly.

## Runtime: 100% `agy` Multi-Bot + OpenBot

- Zero `codex` dependency and zero paid external API billing.
- Every bot runs on `agy` (`antigravity-cli`), differentiated by role and verified model slug in [config/pstack-models.md](config/pstack-models.md):
  - `@pstack-orchestrator` -> `gemini-pro-orchestrator-neon`
  - `@pstack-architect` -> `claude-opus-5-5-high`
  - `@pstack-builder` -> `claude-sonnet-5-5-high`
  - `@pstack-reviewer` -> `gemini-4-neon-xhigh`
- OpenBot enforces sequential turn-taking inside `~/Work/openbot-sandbox` to stay within the 15 GiB RAM ceiling.

## Documentation

- [Workflow Standard](docs/WORKFLOW_STANDARD.md) - full Two-Layer architecture (Strategic Layer -> unmodified `pstack` Execution Layer), 100% `agy` model policy, and host guardrails.
- [Personal Preferences](docs/PERSONAL_PREFERENCES.md) - permanent taste, writing, git, and host rules carried over from legacy dotfiles.
- [OpenBot Setup Guide](docs/OPENBOT_SETUP.md) - sandbox layout, 4-bot roster, and workspace wiring.
- [Changelog](CHANGELOG.md) - version history.

## Install / Sync

```bash
bash scripts/install.sh
```

This links all 47 `pstack` skills into `~/.agents/skills/` (and OpenBot's sandbox home if present) and installs `config/pstack-models.md` to `~/.pstack/models.md`.
