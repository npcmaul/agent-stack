# Changelog

## 1.0.0 - 2026-12-06

- Initialized standalone `npcmaul/agent-stack` repository replacing legacy `npcmaul/dotfiles` agent workflow (legacy `dotfiles` preserved untouched).
- Vendored unmodified [`ahmedbenaw/pstack`](https://github.com/ahmedbenaw/pstack) v1.2.0 (47 skills, 23 engineering principles, `poteto-agent`, `comment-sicko`, `hookify/` guards).
- Configured 100% `agy` multi-family model routing (`Gemini 4` + `Claude 5.5`) in `config/pstack-models.md` and retired `codex`.
- Added OpenBot 4-bot integration templates (`@pstack-orchestrator`, `@pstack-architect`, `@pstack-builder`, `@pstack-reviewer`), workspace contract template, and idempotent `scripts/install.sh`.
- Documented the Two-Layer Standard (Strategic Layer in `second-brain` -> Technical Execution Layer in unmodified `pstack`) in `docs/WORKFLOW_STANDARD.md` and `docs/OPENBOT_SETUP.md`.
