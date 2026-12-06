# AGENTS.md (`agent-stack`)

- Never edit files inside `pstack/`; it is vendored verbatim from `ahmedbenaw/pstack` v1.2.0.
- Keep `config/pstack-models.md` restricted to verified slugs returned by `agy models`.
- Keep all bots 100% `agy`-based (no `codex` or paid external API keys).
- Preserve 15 GiB RAM turn-taking discipline across OpenBot templates and prompts.
- Never couple `second-brain` vault data or secrets into this repository.
