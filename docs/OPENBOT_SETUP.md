# OpenBot `0.92.0` Single-Channel Setup & Wiring Guide (`agent-stack` v3.1)

This guide documents how OpenBot `0.92.0` (`~/Work/openbot-sandbox/home/`) is wired for the **100% English-only, Zero-Terminal Single-Channel 4-Bot Dual-Tier Gemini** workflow (`@orchestrator` + `@swe`, `@harness`, `@ds`).

## 1. Sandbox Layout & Verified OpenBot `0.92.0` Boundaries

- **Owned by OpenBot Desktop GUI (never mutate `openbot.db` via CLI):** creating/updating bots (`name`, `model`, `reasoningEffort`, system prompt `<= 2,000` chars), creating a project channel, setting `leadAgentId = @orchestrator`, attaching the empty project folder (`channel.folders`), and pasting [adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md](../adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md) (`<= 2,000` chars).
- **Automated by `bash scripts/install.sh --isolate-host-plugins`:**
  - `~/.gemini/AGENTS.md` + sandbox -> symlinked to [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md) (`<= 60` lines, 100% English-only).
  - `~/.agents/PRINCIPLES.md` + sandbox -> symlinked to [core/rules/PRINCIPLES.md](../core/rules/PRINCIPLES.md).
  - `~/.gemini/config/agents/comment-sicko.md` (+ sandbox) -> symlinked to `pstack/agents/comment-sicko.md`.
  - `~/.agents/skills/` (+ sandbox + `OpenBot/Agents/agent-*/.agents/skills/`) -> symlinked strictly to the **33 curated skills** in [core/skills/manifest.json](../core/skills/manifest.json) (all `17` authored `core/skills/` auto-discover in `agy`; `16` vendored `pstack` skills load on-demand via `read_file`).
- **Verified Hard vs. Soft Controls in OpenBot `0.92.0`:**
  - **Hard-enforced:** `<= 2` active assignments per channel, native `workspace:<abs-project-path>` & `browser` mutex on `channel_assign`, `8`-subtask cap per root request, `2,000`-char `agentDescription` & channel-instructions cap, `INPUT_LIMITS.agentSkills = 32`, `MemoryHigh=9G` / `MemoryMax=11G` / `TasksMax=768` cgroup, boot `resource-guard.sh` (`>= 90%` RAM / `>= 60%` swap), and Git `pre-commit`/`pre-push` hooks (`verify-hygiene.sh`).
  - **Soft-enforced / Platform Limit:** OpenBot `0.92.0` has **no internal channel sender-ACL hook** (`projection_messaging_allowed_senders` applies only to Discord/Telegram/WhatsApp/Slack). Routing raw user messages solely to `@orchestrator` and preventing unauthorized L2 replies relies on `leadAgentId = @orchestrator` + `CHANNEL_INSTRUCTIONS.md` + L2 1-line refusal guards.
- **Elevated Soft-Enforcement Debt (`agent-roles.json`, `36 > 32` Skills):** Today all 4 bots load `profile=all` (`33` manifest + `3` OpenBot built-in = `36` skills), exceeding `INPUT_LIMITS.agentSkills = 32`. Trigger to resolve: on the first `[SKILL_SCOPE_DRIFT]` incident (skill truncation, cross-branch misfire, or Turn-1 context pressure) or next GUI setup touchpoint, write `~/Work/openbot-sandbox/home/OpenBot/Agents/agent-roles.json` (`{"agent-<uuid-1>": "orchestrator", "agent-<uuid-2>": "swe", "agent-<uuid-3>": "harness", "agent-<uuid-4>": "ds"}`) and re-run `bash scripts/install.sh` (`18-23 <= 32` skills/bot).

## 2. Standard 4-Bot Dual-Tier Gemini Roster (Copy Into OpenBot GUI)

| Bot Handle | Layer | Priority | `agy` Model Slug | Display Name | Effort | Prompt Source (`<= 2,000` chars, English-Only) |
|---|---|---|---|---|---|---|
| `@orchestrator` | L1 (`leadAgentId`) | `100%` | `gemini-4-neon-xhigh` | `Gemini Neon (XHigh)` | `xhigh` | [core/prompts/orchestrator.md](../core/prompts/orchestrator.md) |
| `@swe` | L2 | `45%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` alt) | `Orchestrator (Carbon)` | `high` | [core/prompts/swe.md](../core/prompts/swe.md) |
| `@harness` | L2 | `35%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` alt) | `Orchestrator (Carbon)` | `high` | [core/prompts/harness.md](../core/prompts/harness.md) |
| `@ds` | L2 | `20%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` alt) | `Orchestrator (Carbon)` | `high` | [core/prompts/ds.md](../core/prompts/ds.md) |

## 3. Zero-Terminal Single-Channel Project Launch

1. One-time machine sync: run `bash scripts/install.sh --isolate-host-plugins`, copy the 4 English-only prompts above into OpenBot GUI, and launch OpenBot via `bash adapters/agy-openbot/openbot-sandbox`.
2. Authenticate a 1-repo fine-grained PAT (`Contents` + `Pull requests` RW, `Workflows` OFF) strictly inside `HOME=~/Work/openbot-sandbox/home` via `gh auth login --with-token` (never symlink host `~/.config/gh` or `~/.ssh`).
3. For each new project (**zero manual terminal commands**):
   - Create a new channel in OpenBot GUI with all 4 bots, set **Lead = `@orchestrator`**, attach a **brand-new empty folder** under `~/Work/openbot-sandbox/workspaces/<project-name>` (`channel.folders`), and paste [adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md](../adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md) into Channel Instructions.
   - Post your raw idea in plain English (no workflow commands). `@orchestrator` automatically runs Dunning-Kruger critique + live external/technical research -> adaptive `intent-grill` -> **ONLY after you reply `yes`** runs `scripts/init-workspace.sh <dir> --stack <detected> --init-git` (initializing `.git` on `main` + active `pre-commit`/`pre-push` hooks). Killed ideas leave `0` files on disk.
   - `@orchestrator` puts `[@user]`/`[@swe]`/`[@harness]`/`[@ds]` on line 1, dispatches strictly `1` L2 bot per turn via `channel_assign(..., resources: ["workspace:<abs-dir>"])` (Wave-1-First Merge before Wave 2), verifies via `verify-hygiene.sh --base origin/main --json` (`audit_tier`) + headless `agy -p` Tier 2 fast-path, and presents Touchpoint 2 (`1-Click Push`).
4. Full operational reference: see [GUIDEBOOK.md](GUIDEBOOK.md) and [WORKFLOW_STANDARD.md](WORKFLOW_STANDARD.md).
