# AGENTS.md (`agent-stack` v3.1)

- Never edit files inside `pstack/`; it is vendored verbatim from `backnotprop/pstack` (`0.15.51`) as upstream reference, while `core/skills/manifest.json` activates only the `16` highest-ROI skills alongside `17` curated domain skills (`33` total).
- Keep `config/pstack-models.md` restricted to valid Antigravity `invoke_subagent` tiers (`inherit`, `inherit-parent`, `auto`, `pro`, `flash`, `flash_lite`); raw `agy models` slugs belong only in `adapters/agy-openbot/bots.json` (mirrored to `openbot/bots.json`).
- Keep `core/` 100% harness-agnostic (zero OpenBot or Hermes runtime coupling); isolate runtime specifics strictly under `adapters/agy-openbot/` and `adapters/hermes/`.
- Preserve dual-tier Gemini separation (`@orchestrator` on `gemini-4-neon-xhigh` vs `@swe`/`@harness`/`@ds` on `gemini-pro-orchestrator` / `Orchestrator (Carbon)`), `<= 2000`-char OpenBot prompt cap, `<= 180`-line SkillsBench compactness on authored `SKILL.md` files, and the `90%` hardware utilization guard (`scripts/resource-guard.sh`).
- Never couple `second-brain` vault data, personal `/home/<user>` paths, em dashes, or secrets into this repository.
