# OpenBot Setup & Wiring Guide (`agy`-Only + `backnotprop/pstack` 2-Bot)

This guide documents how OpenBot (`~/Work/openbot-sandbox/home/`) is configured for the 100% `agy` + `backnotprop/pstack` 2-bot workflow.

## 1. Sandbox Layout & GUI vs CLI Boundary

- **Must be done in OpenBot Desktop GUI:** creating/deleting bots and editing bot metadata (`name`, `title`, `model`, `reasoningEffort`, system prompt, and OpenBot UI MCP settings), because `openbot.db` is an event-sourced SQLite database (`orchestration_events` -> `projection_agents`) and direct SQLite writes risk breaking event replay.
- **Automated by `bash scripts/install.sh` (symmetrical across Host and OpenBot Sandbox):**
  - `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` -> symlinked to [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md).
  - `~/.gemini/config/skills.json` and `~/Work/openbot-sandbox/home/.gemini/config/skills.json` -> pointing cleanly to `.agents/skills`.
  - `~/.gemini/config/agents/comment-sicko.md` and `~/Work/openbot-sandbox/home/.gemini/config/agents/comment-sicko.md` -> symlinked to `pstack/agents/comment-sicko.md`.
  - `~/.agents/skills/` and `~/Work/openbot-sandbox/home/.agents/skills/` -> symlinked to all 60 skills in `agent-stack/pstack/skills/` plus valid `agent-stack/custom-skills/` (preserving `grilling` on host if present, and removing legacy overlapping Nix symlinks).
  - `~/Work/openbot-sandbox/home/OpenBot/Agents/agent-*/.agents/skills/` -> symlinked to all 60 skills in `agent-stack/pstack/skills/` plus `custom-skills/` (preserving OpenBot built-in skills).
  - `~/.agents/pstack-models.md` and `~/Work/openbot-sandbox/home/.agents/pstack-models.md` (plus legacy `~/.pstack/models.md` compatibility symlink) -> synced from [config/pstack-models.md](../config/pstack-models.md).
- Re-run `bash scripts/install.sh` any time you create a new bot in the OpenBot GUI so the new bot's workspace immediately inherits all 60 `pstack` skills.
- `~/Work/openbot-sandbox/home/.config/OpenBot/openbot-setup-v2.json` -> `"preferredProvider": "antigravity"`.
- `~/Work/openbot-sandbox/workspaces/` -> active project workspaces (preserved during any OpenBot config reset).

## 2. Standard 2-Bot Roster (True to Lauren Tan's `pstack`)

Lauren Tan's real `pstack` uses one continuous `poteto-agent` plus ephemeral subagents (including `comment-sicko`), not a 4-bot bureaucracy.
In OpenBot + `agy`, we use **2 bots** solely to get true cross-family fresh-context review (since `invoke_subagent` only accepts tiers `inherit | flash_lite | flash | pro`, not raw vendor slugs):

| Bot Handle | Display Name | `agy` Model Slug | Effort | Prompt Source |
|---|---|---|---|---|
| `@poteto` | Poteto Builder | `claude-sonnet-5-5-high` (or `claude-opus-5-5-high` for heavy design) | `high` | [openbot/prompts/poteto.md](../openbot/prompts/poteto.md) |
| `@interrogator` | Cross-Family Interrogator | `gemini-4-neon-xhigh` | `xhigh` | [openbot/prompts/interrogator.md](../openbot/prompts/interrogator.md) |

## 3. Wiring New Project Workspaces

1. Run `bash scripts/init-workspace.sh <workspace-path> [--stack python|ts]` to scaffold `AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, optional stack hard-check starter, and managed Git `pre-commit` + `pre-push` hygiene hooks.
2. Ensure `bash scripts/install.sh` has been run so host and sandbox share identical `AGENTS.md`, skills, `comment-sicko`, and `pstack-models.md`.
3. Before handing off a slice to `@interrogator`, `@poteto` runs `bash ~/Projects/github/npcmaul/agent-stack/scripts/verify-hygiene.sh --base origin/main <workspace-path>`.
4. The managed `pre-push` hook deterministically blocks direct pushes to `main`/`master`, rejects non-`origin` remotes, and runs `verify-hygiene.sh --base` across pushed branch commits.
5. Keep OpenBot turn-taking sequential (`@poteto` -> `@interrogator`) to respect the 15 GiB RAM ceiling.

## 4. Model 2 Seamless PR Delivery (Repo-Scoped PAT + Protected `main`)

OpenBot Sandbox isolates `HOME`/`XDG_CONFIG_HOME` (`~/Work/openbot-sandbox/home`) and applies `systemd-run` memory/task cgroups rather than a Linux container (`bwrap`/Docker), so agents do not inherit host `~/.config/gh` or `~/.ssh` by default, while server-side GitHub controls remain the authoritative non-bypassable boundary.
To let `@poteto` push feature branches, open PRs, and watch GitHub Actions CI without weakening `One-Way Door` safety:

1. **Protect `main` on GitHub (`Settings -> Rules -> Rulesets`):**
   - Target default branch (`main`).
   - Enable **Require a pull request before merging**, **Require status checks to pass** (add all CI job names), **Restrict deletions**, and **Block force pushes**.
2. **Create a 1-repo Fine-Grained PAT on GitHub (`Settings -> Developer settings -> Fine-grained tokens`):**
   - **Repository access:** Only select repositories -> target project repo only (e.g., `npcmaul/jamovai`).
   - **Permissions:** `Contents: Read and write`, `Pull requests: Read and write`, `Actions: Read-only`.
   - **Explicitly keep OFF:** `Workflows` (prevents agents from weakening CI) and `Administration`.
3. **Authenticate `gh` inside the sandbox `HOME` from your host terminal (never pass tokens through agent chat):**
   ```bash
   HOME=~/Work/openbot-sandbox/home XDG_CONFIG_HOME=~/Work/openbot-sandbox/home/.config \
     gh auth login --hostname github.com --git-protocol https --with-token
   HOME=~/Work/openbot-sandbox/home XDG_CONFIG_HOME=~/Work/openbot-sandbox/home/.config \
     gh auth setup-git
   HOME=~/Work/openbot-sandbox/home git config --global user.name "<your-name>"
   HOME=~/Work/openbot-sandbox/home git config --global user.email "<your-email>"
   ```
4. **Never symlink host `~/.config/gh` or `~/.ssh` into `~/Work/openbot-sandbox/home`:** keep blast radius strictly confined to explicitly selected repositories.
5. **Runtime loop:** `@poteto` creates `feat/<slice>` (`<= 400` net logic LoC) -> verifies locally -> `@interrogator` writes `PASS` in `handoff/REVIEW.md` -> `@poteto` runs `git push -u origin <branch>`, opens a PR using `.github/PULL_REQUEST_TEMPLATE.md`, and runs `gh run watch` -> human completes the 4-Step Active Review Loop in [HUMAN_MERGE_GATE.md](HUMAN_MERGE_GATE.md) before merging to `main`.
