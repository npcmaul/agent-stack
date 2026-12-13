# OpenBot Setup & Wiring Guide (`agy`-Only + Seamless `pstack` + `/slice-grill` 2-Bot)

This guide documents how OpenBot (`~/Work/openbot-sandbox/home/`) is configured for the 100% `agy` + unmodified `backnotprop/pstack` + `/slice-grill` 2-bot workflow.

## 1. Sandbox Layout & GUI vs CLI Boundary

- **Must be done in OpenBot Desktop GUI:** creating/deleting bots and editing bot metadata (`name`, `title`, `model`, `reasoningEffort`, system prompt, and OpenBot UI MCP settings), because `openbot.db` is an event-sourced SQLite database (`orchestration_events` -> `projection_agents`) and direct SQLite writes risk breaking event replay.
- **Automated by `bash scripts/install.sh` (symmetrical across Host and OpenBot Sandbox):**
  - `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` -> symlinked to [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md).
  - `~/.gemini/config/skills.json` and `~/Work/openbot-sandbox/home/.gemini/config/skills.json` -> pointing cleanly to `.agents/skills`.
  - `~/.gemini/config/agents/comment-sicko.md` and `~/Work/openbot-sandbox/home/.gemini/config/agents/comment-sicko.md` -> symlinked to `pstack/agents/comment-sicko.md`.
  - `~/.agents/skills/` and `~/Work/openbot-sandbox/home/.agents/skills/` -> symlinked to all 60 skills in `agent-stack/pstack/skills/` plus valid `agent-stack/custom-skills/` (including `slice-grill`, preserving `grilling` on host, and removing legacy overlapping Nix symlinks).
  - `~/Work/openbot-sandbox/home/OpenBot/Agents/agent-*/.agents/skills/` -> symlinked to all 60 skills in `agent-stack/pstack/skills/` plus `custom-skills/` (`slice-grill`).
  - `~/.agents/pstack-models.md` and `~/Work/openbot-sandbox/home/.agents/pstack-models.md` (plus legacy `~/.pstack/models.md` compatibility symlink) -> synced from [config/pstack-models.md](../config/pstack-models.md).
- Re-run `bash scripts/install.sh` any time you add a custom skill or create a new bot in the OpenBot GUI.
- `~/Work/openbot-sandbox/home/.config/OpenBot/openbot-setup-v2.json` -> `"preferredProvider": "antigravity"`.
- `~/Work/openbot-sandbox/workspaces/` -> active project workspaces (preserved during any OpenBot config reset).

## 2. Standard 2-Bot Roster & Updating Prompts in OpenBot GUI

Lauren Tan's real `pstack` uses one continuous `poteto-agent` plus ephemeral subagents (`comment-sicko`).
In OpenBot + `agy`, we use **2 bots** solely to achieve true cross-family fresh-context review (`invoke_subagent` accepts tiers `inherit | flash_lite | flash | pro`, not raw vendor slugs):

| Bot Handle | Display Name | `agy` Model Slug | Effort | Prompt Source |
|---|---|---|---|---|
| `@poteto` | Poteto Builder | `claude-sonnet-5-5-high` (or `claude-opus-5-5-high` for heavy design) | `high` | [openbot/prompts/poteto.md](../openbot/prompts/poteto.md) |
| `@interrogator` | Cross-Family Interrogator | `gemini-4-neon-xhigh` | `xhigh` | [openbot/prompts/interrogator.md](../openbot/prompts/interrogator.md) |

**Mandatory manual sync step after updating `openbot/prompts/*.md`:**
1. Run `bash scripts/install.sh` so `custom-skills/slice-grill` is symlinked into Host, Sandbox, and every `OpenBot/Agents/agent-*/.agents/skills/` directory.
2. Open OpenBot Desktop GUI -> Settings / Agents -> **`@poteto`** -> replace its system prompt verbatim with the contents of [openbot/prompts/poteto.md](../openbot/prompts/poteto.md) (`<= 2000` chars).
3. Open **`@interrogator`** -> replace its system prompt verbatim with the contents of [openbot/prompts/interrogator.md](../openbot/prompts/interrogator.md) (`<= 2000` chars).
4. Start a fresh chat session in OpenBot so both bots pick up the updated prompts and `/slice-grill` skill cleanly.

## 3. Wiring Project Workspaces

1. Run `bash scripts/init-workspace.sh <workspace-path> [--stack python|ts]` to scaffold `AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, optional stack hard-check starter, and managed Git `pre-commit` + `pre-push` hygiene hooks.
2. Before handing off a slice to `@interrogator`, `@poteto` runs `bash ~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh --base origin/main <workspace-path>`.
3. The managed `pre-push` hook deterministically blocks direct pushes to `main`/`master`, rejects non-`origin` remotes, and runs `verify-hygiene.sh --base` across pushed branch commits.
4. Keep OpenBot turn-taking sequential (`@poteto` -> `@interrogator`) to respect the 15 GiB RAM ceiling.

## 4. Seamless Solo Evidence Push-to-Next-Slice Setup (Repo-Scoped PAT)

OpenBot Sandbox isolates `HOME`/`XDG_CONFIG_HOME` (`~/Work/openbot-sandbox/home`) so bots do not inherit host `~/.config/gh` or `~/.ssh` by default.
To enable **1-Click Push inside OpenBot -> Auto Next-Slice `/slice-grill`** without switching to a host terminal or GitHub web UI on every slice:

1. **Create a 1-repo Fine-Grained PAT on GitHub (`Settings -> Developer settings -> Fine-grained tokens`):**
   - **Repository access:** Only select repositories -> target project repo only (e.g., `npcmaul/jamovai`).
   - **Permissions:** `Contents: Read and write`, `Pull requests: Read and write`, `Actions: Read-only`.
   - **Explicitly keep OFF:** `Workflows` (prevents agents from weakening CI) and `Administration`.
   - For Solo Evidence Mode (seamless squash-merge right after you click Approve Push in OpenBot), allow PR auto/squash merge on that repo while keeping `.github/workflows/` protected via PAT scope and keeping direct `main` pushes blocked by the local `pre-push` hook.
2. **Authenticate `gh` inside the sandbox `HOME` from your host terminal (never pass tokens through agent chat):**
   ```bash
   HOME=~/Work/openbot-sandbox/home XDG_CONFIG_HOME=~/Work/openbot-sandbox/home/.config \
     gh auth login --hostname github.com --git-protocol https --with-token
   HOME=~/Work/openbot-sandbox/home XDG_CONFIG_HOME=~/Work/openbot-sandbox/home/.config \
     gh auth setup-git
   HOME=~/Work/openbot-sandbox/home git config --global user.name "<your-name>"
   HOME=~/Work/openbot-sandbox/home git config --global user.email "<your-email>"
   ```
3. **Never symlink host `~/.config/gh` or `~/.ssh` into `~/Work/openbot-sandbox/home`:** keep blast radius strictly confined to explicitly selected repositories.
4. **Runtime Loop (All Inside OpenBot):**
   `Pre-Slice /slice-grill` (you reply `yes` or override) -> `@poteto` builds `feat/<slice>` (`<= 400` LoC) + live verify + `verify-hygiene.sh` -> `@interrogator` audits fresh context -> writes `PASS` to `handoff/REVIEW.md` + updates `docs/ROADMAP.md` & `docs/FEATURE_MAP.md` -> `@poteto` shows **1-Screen Evidence Report** -> you click **Approve Push** in OpenBot -> `@poteto` pushes (and squash-merges PR + pulls `main` if `gh` PAT is set) -> `@poteto` **immediately opens `/slice-grill` for the next `TODO` slice in `docs/ROADMAP.md`**.
