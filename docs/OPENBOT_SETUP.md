# OpenBot Setup & Wiring Guide (`agy`-Only + `pstack`)

This guide documents how OpenBot (`~/Work/openbot-sandbox/home/`) is configured for the 100% `agy` + `pstack` workflow.

## 1. Sandbox Layout & GUI vs CLI Boundary

- **Must be done in OpenBot Desktop GUI:** creating/deleting bots and editing bot metadata (`name`, `title`, `model`, `reasoningEffort`, system prompt, and OpenBot UI MCP settings), because `openbot.db` is an event-sourced SQLite database (`orchestration_events` -> `projection_agents`) and direct SQLite writes risk breaking event replay.
- **Automated by `bash scripts/install.sh`:**
  - `~/Work/openbot-sandbox/home/.agents/skills/` -> symlinked to all 47 skills in `agent-stack/pstack/skills/`.
  - `~/Work/openbot-sandbox/home/OpenBot/Agents/agent-*/.agents/skills/` -> symlinked to all 47 skills in `agent-stack/pstack/skills/` (preserving OpenBot's 3 built-in skills).
  - `~/Work/openbot-sandbox/home/.pstack/models.md` -> synced from [config/pstack-models.md](../config/pstack-models.md).
- Re-run `bash scripts/install.sh` any time you create a new bot in the OpenBot GUI so the new bot's workspace immediately inherits all 47 `pstack` skills.
- `~/Work/openbot-sandbox/home/.config/OpenBot/openbot-setup-v2.json` -> `"preferredProvider": "antigravity"`.
- `~/Work/openbot-sandbox/workspaces/` -> active project workspaces (preserved during any OpenBot config reset).
- Non-`agy` legacy CLI directories (`.codex`, `.grok`, `.kimi-code`, `.pi`, `.config/opencode`) are removed from the sandbox home.

## 2. Standard 4-Bot Roster

All four bots use the `antigravity` (`agy`) provider and differ only by model and system instructions:

| Bot Handle | Display Name | `agy` Model Slug | Effort | Prompt Source |
|---|---|---|---|---|
| `@pstack-orchestrator` | pstack Orchestrator | `gemini-pro-orchestrator-neon` | `high` | [openbot/prompts/orchestrator.md](../openbot/prompts/orchestrator.md) |
| `@pstack-architect` | pstack Architect | `claude-opus-5-5-high` | `high` | [openbot/prompts/architect.md](../openbot/prompts/architect.md) |
| `@pstack-builder` | pstack Builder | `claude-sonnet-5-5-high` | `high` | [openbot/prompts/builder.md](../openbot/prompts/builder.md) |
| `@pstack-reviewer` | pstack Reviewer | `gemini-4-neon-xhigh` | `xhigh` | [openbot/prompts/reviewer.md](../openbot/prompts/reviewer.md) |

## 3. Wiring New Project Workspaces

1. Copy [openbot/WORKSPACE_AGENTS_TEMPLATE.md](../openbot/WORKSPACE_AGENTS_TEMPLATE.md) into the project root as `AGENTS.md`.
2. Ensure `bash scripts/install.sh` has been run so both host `~/.agents/skills/` and sandbox `~/Work/openbot-sandbox/home/.agents/skills/` point to `agent-stack/pstack/skills/`.
3. Verify `agy models` succeeds and `~/.pstack/models.md` matches the desired slugs.
4. Keep OpenBot channel handoffs sequential (`@pstack-orchestrator` -> `@pstack-architect` -> `@pstack-builder` -> `@pstack-reviewer`) to respect the 15 GiB RAM ceiling.
