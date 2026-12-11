# AGENTS.md (`agent-stack`)

- Never edit files inside `pstack/`; it is vendored verbatim from `backnotprop/pstack` (`0.15.51`).
- Keep `config/pstack-models.md` restricted to valid Antigravity `invoke_subagent` tiers (`inherit`, `inherit-parent`, `auto`, `pro`, `flash`, `flash_lite`); raw `agy models` slugs belong only in `openbot/bots.json`.
- Keep all bots 100% `agy`-based (no `codex` or paid external API keys).
- Preserve 15 GiB RAM turn-taking discipline across OpenBot templates and prompts.
- Never couple `second-brain` vault data or secrets into this repository.
