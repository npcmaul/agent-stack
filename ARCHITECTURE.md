# System Architecture and Control Flow

This document defines the architectural layers, component contracts, and runtime control flow of `agent-stack` v2.0.
Every unit listed below maps directly to executable scripts or configuration files in this repository.

---

## 1. Architectural Principles

1. **Single Source of Truth:** All global agent instructions, skills, subagents, and Antigravity model tiers originate from `agent-stack` and sync identically to Host `agy` and OpenBot Sandbox via [scripts/install.sh](scripts/install.sh).
2. **Unmodified Upstream Invariant:** Files inside `pstack/` mirror [`backnotprop/pstack`](https://github.com/backnotprop/pstack) verbatim with zero local edits so upstream updates drop in cleanly via `rsync`.
3. **One Continuous Engineering Context + One Fresh-Context Reviewer:** Following Lauren Tan's real `pstack` design, `@poteto` owns the full `/poteto-mode` lifecycle while `@interrogator` provides independent cross-family review (`gemini-4-neon-xhigh` vs Claude builder).
4. **Static Append-Only Global Prefix:** [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) stays `<= 60` lines with zero timestamps or volatile session state to keep prompt caches warm.
5. **Deterministic Hygiene Before Handoff:** [scripts/verify-hygiene.sh](scripts/verify-hygiene.sh) enforces anti-cheat and secret checks via exit codes rather than prose reminders alone.

---

## 2. Five-Layer Decomposition

| Layer | Name | Owned Files | Runtime Targets | Invariants |
|---|---|---|---|---|
| **L0** | **Runtime & Containment** | [openbot/openbot-sandbox](openbot/openbot-sandbox) | `mise` `agy` binary + `systemd-run --user --scope` | Single CLI (`agy`); `MemoryHigh=5G`, `MemoryMax=6G`, `TasksMax=512`; sequential turn-taking under 15 GiB RAM ceiling |
| **L1** | **Global Rules** | [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) | `~/.gemini/AGENTS.md`, `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` | Identical symlink in Host and Sandbox; replaces legacy Nix store symlinks |
| **L2** | **Skills, Subagents & Model Tiers** | `pstack/skills/*`, `pstack/agents/comment-sicko.md`, [config/pstack-models.md](config/pstack-models.md) | `~/.agents/skills/`, `~/.gemini/config/agents/`, `~/.agents/pstack-models.md`, `OpenBot/Agents/agent-*/.agents/skills/` | 60 unmodified `pstack` skills; `0` overlapping legacy Nix skills; `0` duplicate `omarchy*` symlinks; Antigravity-only tiers (`inherit-parent`, `pro`, `flash`) |
| **L3** | **Tools & Plugins** | External `agy` MCP config and `~/.gemini/config/plugins/` | Host & Sandbox `agy` sessions | Preserved untouched by `install.sh`; domain plugins remain decoupled from `pstack` |
| **L4** | **Project Workspace Contract** | [openbot/WORKSPACE_AGENTS_TEMPLATE.md](openbot/WORKSPACE_AGENTS_TEMPLATE.md), [openbot/BRIEF_TEMPLATE.md](openbot/BRIEF_TEMPLATE.md), [scripts/init-workspace.sh](scripts/init-workspace.sh) | `<workspace>/AGENTS.md`, `<workspace>/handoff/BRIEF.md`, `<workspace>/handoff/REVIEW.md` | Explicit Strategic Layer qualification before `@poteto` implementation |

---

## 3. Component Contracts

| Component | Path | Inputs | Outputs / Side Effects | Failure Mode |
|---|---|---|---|---|
| **Symmetrical Installer** | [scripts/install.sh](scripts/install.sh) | `config/`, `pstack/` | Symlinks `GLOBAL_AGENTS.md`, `60` skills, `comment-sicko.md`; writes `skills.json` and `pstack-models.md`; removes legacy overlapping symlinks | Non-zero exit (`set -euo pipefail`) |
| **Workspace Scaffolder** | [scripts/init-workspace.sh](scripts/init-workspace.sh) | `<workspace-path>` | Creates `AGENTS.md` and `handoff/BRIEF.md` without overwriting existing files | Exit `1` if path argument is omitted |
| **Hygiene Gate** | [scripts/verify-hygiene.sh](scripts/verify-hygiene.sh) | `<git-repo-path>` | Checks `git diff --check` (excluding vendored `pstack/`), sensitive filenames, anti-cheat markers, and raw secret patterns | Exit `2` on any violation; exit `0` on `PASS` |
| **Smoke Benchmark** | [scripts/smoke-test-benchmark.sh](scripts/smoke-test-benchmark.sh) | Live Host, Sandbox, and ephemeral `/tmp` repo | Runs 17 weighted checks across 4 categories and prints `BENCHMARK SCORE: X / 100` | Exit `1` if score `< 100` |
| **OpenBot Launcher** | [openbot/openbot-sandbox](openbot/openbot-sandbox) | Latest `~/Applications/OpenBot-*-x86_64.AppImage` | Isolates `HOME` and XDG paths under `~/Work/openbot-sandbox/home` inside a `systemd-run` memory-capped scope | Exit `1` if AppImage is missing |

---

<img src="docs/assets/end-to-end-workflow.svg" alt="End-to-end workflow: strategic layer, @poteto execution, hygiene gate, @interrogator review loop" width="100%">

## 4. Runtime Control Flow & Boundaries

### 4.1 GUI vs CLI Automation Boundary in OpenBot

- **OpenBot Desktop GUI owns:** Bot creation, deletion, model slug selection, and system prompt binding inside `openbot.db` (event-sourced SQLite).
- **CLI (`scripts/install.sh`) owns:** Filesystem synchronization of `GLOBAL_AGENTS.md`, `skills.json`, `comment-sicko.md`, `pstack-models.md`, and all `60` `pstack` skills into every `OpenBot/Agents/agent-*/.agents/skills/` directory.

### 4.2 Delivery and Review Loop

1. Human qualifies scope in `second-brain` and fills `handoff/BRIEF.md`.
2. `@poteto` runs `/poteto-mode`, executes implementation and real runtime verification (`principle-prove-it-works`), runs `/no-comments` via `comment-sicko`, and passes `scripts/verify-hygiene.sh`.
3. `@poteto` mentions `@interrogator` with diff scope and exact verification commands.
4. `@interrogator` audits in fresh context on Gemini 4 Neon (`xhigh`) and writes `PASS` or `NEEDS_FIX` to `handoff/REVIEW.md`.
5. If any gate fails `3` consecutive times (`MAX_RETRIES=3`), execution stops and raw error evidence escalates to the human.
