# System Architecture and Control Flow

This document defines the architectural layers, component contracts, and runtime control flow of `agent-stack` v2.3.0.
Every unit listed below maps directly to executable scripts, CI workflows, or configuration files in this repository.

---

## 1. Architectural Principles

1. **Single Source of Truth:** All global agent instructions, skills (`pstack/` + `custom-skills/`), subagents, and Antigravity model tiers originate from `agent-stack` and sync identically to Host `agy` and OpenBot Sandbox via [scripts/install.sh](scripts/install.sh).
2. **Unmodified Upstream + Own Set of Knives:** Files inside `pstack/` mirror [`backnotprop/pstack`](https://github.com/backnotprop/pstack) verbatim with zero local edits, while personal workflow skills live separately under `custom-skills/`.
3. **Hard Enforcement > Soft Rules:** `AGENTS.md` and skills are secondary guidance; primary enforcement lives in GitHub Actions CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)), Git `pre-commit` hygiene hooks, strict types/linters, and deterministic CLIs.
4. **One Continuous Engineering Context + One Fresh-Context Reviewer:** Following Lauren Tan's real `pstack` design, `@poteto` owns the full `/poteto-mode` lifecycle while `@interrogator` provides independent cross-family review (`gemini-4-neon-xhigh` vs Claude builder).
5. **Static Append-Only Global Prefix:** [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) stays `<= 60` lines with zero timestamps or volatile session state to keep prompt caches warm.
6. **Trust Ladder & One-Way Door Discipline:** Autonomy scales incrementally with programmatic verifiability; irreversible `One-Way Door` work always stops at a human gate.

---

## 2. Five-Layer Decomposition

| Layer | Name | Owned Files | Runtime Targets | Invariants |
|---|---|---|---|---|
| **L0** | **Runtime, CI & Containment** | [openbot/openbot-sandbox](openbot/openbot-sandbox), [.github/workflows/ci.yml](.github/workflows/ci.yml) | `mise` `agy` binary + `systemd-run --user --scope` + GitHub Actions | Single CLI (`agy`); `MemoryHigh=5G`, `MemoryMax=6G`, `TasksMax=512`; CI validates scripts, hygiene, and smoke benchmark on every push/PR |
| **L1** | **Global Rules** | [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) | `~/.gemini/AGENTS.md`, `~/Work/openbot-sandbox/home/.gemini/AGENTS.md` | Identical symlink in Host and Sandbox; replaces legacy Nix store symlinks |
| **L2** | **Skills, Subagents & Model Tiers** | `pstack/skills/*`, `custom-skills/*`, `pstack/agents/comment-sicko.md`, [config/pstack-models.md](config/pstack-models.md) | `~/.agents/skills/`, `~/.gemini/config/agents/`, `~/.agents/pstack-models.md`, `OpenBot/Agents/agent-*/.agents/skills/` | `60` unmodified `pstack` skills + custom skills (`0` name collisions); `0` overlapping legacy Nix skills; `0` duplicate `omarchy*` symlinks; Antigravity-only tiers |
| **L3** | **Tools, Plugins & Telemetry Mining** | External `agy` MCP config, `~/.gemini/config/plugins/`, [scripts/mine-transcripts.py](scripts/mine-transcripts.py), [scripts/eval-sandbox.sh](scripts/eval-sandbox.sh) | Host & Sandbox `agy` sessions + `/tmp/work-task-*` | Secret-redacted transcript mining feeds `/reflect` & `/correct`; anti-bias neutral eval sandboxes prevent eval-awareness |
| **L4** | **Project Contract & Hard Hooks** | [openbot/WORKSPACE_AGENTS_TEMPLATE.md](openbot/WORKSPACE_AGENTS_TEMPLATE.md), [openbot/BRIEF_TEMPLATE.md](openbot/BRIEF_TEMPLATE.md), [openbot/ROADMAP_TEMPLATE.md](openbot/ROADMAP_TEMPLATE.md), [openbot/FEATURE_MAP_TEMPLATE.md](openbot/FEATURE_MAP_TEMPLATE.md), [openbot/GARDENING_QUEUE_TEMPLATE.md](openbot/GARDENING_QUEUE_TEMPLATE.md), [openbot/PULL_REQUEST_TEMPLATE.md](openbot/PULL_REQUEST_TEMPLATE.md), [docs/HUMAN_MERGE_GATE.md](docs/HUMAN_MERGE_GATE.md), [scripts/init-workspace.sh](scripts/init-workspace.sh) | `<workspace>/AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `.git/hooks/pre-commit`, `.git/hooks/pre-push` | Wang 4-Step + Prototyping, interruptible `ROADMAP.md`, Feature Map day-1, Solo Evidence 2-Touchpoint loop, and managed Git `pre-commit` + `pre-push` hygiene hooks |

---

## 3. Component Contracts

| Component | Path | Inputs | Outputs / Side Effects | Failure Mode |
|---|---|---|---|---|
| **Symmetrical Installer** | [scripts/install.sh](scripts/install.sh) | `config/`, `pstack/`, `custom-skills/` (`--help`, `--dry-run`) | Symlinks `GLOBAL_AGENTS.md`, `60` pstack + custom skills, `comment-sicko.md`; writes `skills.json` and `pstack-models.md`; cleans legacy overlaps | Non-zero exit (`set -euo pipefail`) or custom/upstream name collision |
| **Workspace Scaffolder** | [scripts/init-workspace.sh](scripts/init-workspace.sh) | `<workspace-path> [--stack python\|ts]` (`--help`, `--dry-run`) | Creates `AGENTS.md`, `handoff/BRIEF.md`, `handoff/GARDENING_QUEUE.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `.github/PULL_REQUEST_TEMPLATE.md`, optional stack starter, and managed Git `pre-commit` + `pre-push` hygiene hooks | Exit `1` if path argument is omitted or stack is unsupported |
| **Hygiene Gate** | [scripts/verify-hygiene.sh](scripts/verify-hygiene.sh) | `<git-repo-path>` (`--help`, `--json`) | Runs 5 checks: `git diff --check` (excluding `pstack/`), sensitive filenames, code anti-cheat markers, actionable lint/type suppression blocking, and raw secret patterns | Exit `2` on any violation; exit `0` on `PASS` |
| **Transcript Miner** | [scripts/mine-transcripts.py](scripts/mine-transcripts.py) | `--dir <brain-dir>` (read-only) | Secret-redacted Markdown or JSON summary of recurring failures, non-zero exits, sandbox blocks, and user corrections | Exit `1` if target directory does not exist |
| **Anti-Bias Eval Sandbox** | [scripts/eval-sandbox.sh](scripts/eval-sandbox.sh) | Optional `<fixture-dir>` | Creates `/tmp/work-task-XXXXXX` Git repo with neutral naming (no `eval`/`test`/`grade` words) to prevent agent eval-awareness | Exit `1` if fixture directory is missing |
| **Smoke Benchmark** | [scripts/smoke-test-benchmark.sh](scripts/smoke-test-benchmark.sh) | Live Host, Sandbox, and ephemeral `/tmp` fixtures (`--help`) | Runs 24 weighted checks (`100` points) across 5 categories and prints `BENCHMARK SCORE: X / 100` | Exit `1` if score `< 100` |
| **OpenBot Launcher** | [openbot/openbot-sandbox](openbot/openbot-sandbox) | Latest `~/Applications/OpenBot-*-x86_64.AppImage` | Isolates `HOME` and XDG paths under `~/Work/openbot-sandbox/home` inside a `systemd-run` memory-capped scope | Exit `1` if AppImage is missing |

---

<img src="docs/assets/end-to-end-workflow.svg" alt="End-to-end workflow: strategic layer, @poteto execution, hygiene gate, @interrogator review loop" width="100%">

## 4. Runtime Control Flow & Boundaries

### 4.1 GUI vs CLI Automation Boundary in OpenBot

- **OpenBot Desktop GUI owns:** Bot creation, deletion, model slug selection, and system prompt binding inside `openbot.db` (event-sourced SQLite).
- **CLI (`scripts/install.sh`) owns:** Filesystem synchronization of `GLOBAL_AGENTS.md`, `skills.json`, `comment-sicko.md`, `pstack-models.md`, all `60` `pstack` skills, and `custom-skills/` into Host, Sandbox, and every `OpenBot/Agents/agent-*/.agents/skills/` directory.

### 4.2 Seamless Delivery, `/slice-grill` & Review Loop

1. During Alexandr Wang Step 1-2, operator qualifies `handoff/BRIEF.md`, settles novel `0 -> 1` forks via throwaway `playbooks/prototype.md` if needed, and locks interruptible slices in `docs/ROADMAP.md` (`playbooks/multi-phase-plan.md`).
2. Before coding each slice, `@poteto` runs 1 frontier round of `/slice-grill` (silently pre-polished via `/reframe` + `/sharpen` with real-world best references as defaults); operator replies `yes`, overrides preferences, or interrupts `docs/ROADMAP.md`.
3. `@poteto` executes `/poteto-mode` on `feat/<slice>` (`<= 400` net logic LoC), proves behavior on the live artifact, runs `/no-comments` via `comment-sicko`, passes `scripts/verify-hygiene.sh --base origin/main`, and mentions `@interrogator`.
4. `@interrogator` audits in fresh context (`gemini-4-neon-xhigh`), writes `PASS` or `NEEDS_FIX` + 1-line Top Finding Fixed to `handoff/REVIEW.md`, appends recurring patterns to `handoff/GARDENING_QUEUE.md`, and on `PASS` updates slice status directly in `docs/ROADMAP.md` and `docs/FEATURE_MAP.md`.
5. `@poteto` shows a **1-Screen Evidence Report** inside OpenBot and waits for **1-Click Push approval**; after push (and squash-merge + `git pull` when `gh` PAT is set), `@poteto` immediately opens `/slice-grill` for the next `TODO` slice in `docs/ROADMAP.md`.
