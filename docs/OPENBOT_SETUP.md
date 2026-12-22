# OpenBot Setup & Wiring Guide (`agent-stack` v3.1 - 4-Bot Dual-Tier Gemini `agy`)

This guide documents how OpenBot (`~/Work/openbot-sandbox/home/`) is wired for the **4-bot Dual-Tier Gemini Hybrid Physical 2-Layer** workflow (`@orchestrator` + `@swe`, `@harness`, `@ds`).

## 1. Sandbox Layout & GUI vs CLI Boundary

- **Must be done in OpenBot Desktop GUI:** creating/deleting bots and updating bot metadata (`name`, `model`, `reasoningEffort`, system prompt), because `openbot.db` is an event-sourced SQLite store (`orchestration_events` -> `projection_agents`).
- **Automated by `bash scripts/install.sh --isolate-host-plugins`:**
  - `~/.gemini/AGENTS.md` and `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` -> symlinked to [config/GLOBAL_AGENTS.md](../config/GLOBAL_AGENTS.md).
  - `~/.agents/PRINCIPLES.md` and sandbox copy -> symlinked to [core/rules/PRINCIPLES.md](../core/rules/PRINCIPLES.md).
  - `~/.gemini/config/agents/comment-sicko.md` (+ sandbox) -> symlinked to `pstack/agents/comment-sicko.md`.
  - `~/.agents/skills/` (+ sandbox + `OpenBot/Agents/agent-*/.agents/skills/`) -> symlinked strictly to the **33 curated skills** in [core/skills/manifest.json](../core/skills/manifest.json) (pruning `44` low-ROI `pstack` symlinks and preserving `grilling` on host).
  - `--isolate-host-plugins` moves bloated global `vercel-plugin` and `data-agent-kit-plugin` to `~/.gemini/config/plugins-disabled/` (opt-in per project via `.agents/plugins/`).
- **Deferred Soft-Enforcement Debt (`agent-roles.json`, `profile=all` today):** Per-role skill scoping in `manifest.json` is NOT currently enforced in OpenBot GUI (all 4 bots load `profile=all` = `33` manifest + `3` built-in OpenBot skills). Trigger to resolve: on the first cross-branch skill misfire / Turn-1 context-pressure incident (logged as `[SKILL_SCOPE_DRIFT]` in `handoff/GARDENING_QUEUE.md`) or next manual OpenBot GUI setup touchpoint, write `~/Work/openbot-sandbox/home/OpenBot/Agents/agent-roles.json` (`{"agent-<uuid-1>": "orchestrator", "agent-<uuid-2>": "swe", "agent-<uuid-3>": "harness", "agent-<uuid-4>": "ds"}`) and re-run `bash scripts/install.sh`.

## 2. Standard 4-Bot Dual-Tier Gemini Roster (Copy Into OpenBot GUI)

| Bot Handle | Layer | Priority | `agy` Model Slug | Display Name | Effort | Prompt Source (`<= 2000` chars) |
|---|---|---|---|---|---|---|
| `@orchestrator` | L1 | `100%` | `gemini-4-neon-xhigh` | `Gemini Neon (XHigh)` | `xhigh` | [core/prompts/orchestrator.md](../core/prompts/orchestrator.md) |
| `@swe` | L2 | `45%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` heavy alt) | `Orchestrator (Carbon)` | `high` | [core/prompts/swe.md](../core/prompts/swe.md) |
| `@harness` | L2 | `35%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` heavy alt) | `Orchestrator (Carbon)` | `high` | [core/prompts/harness.md](../core/prompts/harness.md) |
| `@ds` | L2 | `20%` | `gemini-pro-orchestrator` (`gemini-pro-orchestrator-neon` heavy alt) | `Orchestrator (Carbon)` | `high` | [core/prompts/ds.md](../core/prompts/ds.md) |

**Manual GUI sync after migrating to v3.1:**
1. Run `bash scripts/install.sh --isolate-host-plugins`.
2. In OpenBot Desktop GUI -> Agents: create/rename the 4 bots above, pin their exact model slugs (`gemini-4-neon-xhigh` for `@orchestrator`, `gemini-pro-orchestrator` / `Orchestrator (Carbon)` for `@swe`, `@harness`, `@ds`), and paste each `core/prompts/<role>.md` verbatim.
3. Optional: write `agent-roles.json` with the 4 UUIDs and re-run `bash scripts/install.sh` for strict `15-20` skill scoping per bot.
4. Launch OpenBot via `bash adapters/agy-openbot/openbot-sandbox` (runs `scripts/resource-guard.sh --check-spawn` at boot and enforces `MemoryHigh=9G` / `MemoryMax=11G` / `TasksMax=768` inside your `90%` hardware ceiling; note that GUI `@mention` triggers cannot be intercepted by hooks).

## 3. Wiring Workspaces & Seamless Repo-Scoped PAT Push

1. Run `bash scripts/init-workspace.sh <workspace-path> --stack <ts-react|python-harness|python-ds|hybrid>` to scaffold `AGENTS.md`, `DESIGN.md`, `handoff/BRIEF.md`, `handoff/FALSIFICATION_BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, stack starters, and managed Git `pre-commit` + `pre-push` hygiene hooks.
2. Authenticate a 1-repo fine-grained PAT (`Contents` + `Pull requests` RW, `Workflows` OFF) strictly inside `HOME=~/Work/openbot-sandbox/home` using `gh auth login --with-token` from your host terminal (never symlink host `~/.config/gh` or `~/.ssh` into the sandbox).
3. Runtime loop: `User <-> @orchestrator` (`intent-grill` + `DESIGN.md` + `BRIEF.md`) -> `@swe` / `@harness` / `@ds` (**default sequential `1` bot at a time + Pola A merge Wave 1 to `main` before Wave 2**; manual parallel `<= 2` requires separate `git worktree` checkouts when `resource-guard.sh` is `GREEN` - see [WORKFLOW_STANDARD.md §3.4](WORKFLOW_STANDARD.md#34-concurrency-policy-default-sequential--pola-a-manual-worktree-exception-suspension--graduation)) -> `@orchestrator` **L2-Isolated Verification-First Review** (escalate Tier 2/3 to new thread / cross-vendor CLI per [WORKFLOW_STANDARD.md §3.5](WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)) -> 1-Screen Headline Report + 1-Click Push -> next `TODO` slice.
4. Full operational reference: see [GUIDEBOOK.md](GUIDEBOOK.md) for daily playbooks, `agent-roles.json` scoping details, `90%` hardware guard thresholds, and `20` troubleshooting QnAs.
