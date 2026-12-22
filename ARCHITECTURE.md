# System Architecture and Control Flow (`agent-stack` v3.1)

This document defines the architectural layers, executable component contracts, and runtime control flow of `agent-stack` v3.1.
Every unit listed below maps directly to executable scripts, JSON schemas, CI workflows, or configuration files in this repository.
For the step-by-step English-only operational journey, OpenBot `0.92.0` capability matrix, full `33`-skill catalog, steering cheatsheet, residual gap audit, and anti-critique QnAs, see [docs/GUIDEBOOK.md](docs/GUIDEBOOK.md).

---

## 1. Architectural Principles (Earned Empirically)

1. **Hybrid Physical 2-Layer, Direct Single-Context Default:** Local isolated `agy` benchmarks proved default 2-hop nesting (`L1 -> L2 Sub-Orchestrator -> 3x L3`) scored identically (`12/12`) to 1-hop direct execution while burning `3.82x` total tokens (`2.69M` vs `704k`), `4.17x` turns (`50` vs `12`), and running `68.4%` slower (`617s` vs `367s`). Therefore, `@orchestrator` (Layer 1) routes to autonomous Layer 2 domain branches (`@swe`, `@harness`, `@ds`) that execute **directly in one continuous context** by default, spawning `<= 2` disjoint subagents ONLY for `> 400` LoC splits, breadth-first sweeps, or parallel evals when RAM `< 80%`.
2. **Dual-Tier Gemini Role Separation & Risk-Tiered Audits:** `@orchestrator` runs **`gemini-4-neon-xhigh`** (`Gemini Neon XHigh`) for discovery, strategy, routing, and **L2-Isolated Verification-First Review** (escalating to new-thread fresh-context or cross-vendor CLI audits by risk per [docs/WORKFLOW_STANDARD.md §3.5](docs/WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)), while `@swe`, `@harness`, and `@ds` build on **`gemini-pro-orchestrator`** (`Orchestrator (Carbon)`, with `gemini-pro-orchestrator-neon` as optional heavy alternative).
3. **Compact Skills Beat Bloated Packs (`-74.4%` Subtraction):** Local A/B testing on `flash` proved `3` compact domain skills (`~900` tokens) lifted behavioral pass rate from `9/12` (`75%`, purple/Inter slop + `# noqa`) to `12/12` (`100%`, `+25 pp`, zero suppressions) while using `9.2%` fewer tokens (`573k` vs `631k`). `core/skills/manifest.json` activates exactly `33` skills (`16` verbatim `pstack` + `17` authored `<= 180`-line skills) and `--isolate-host-plugins` removes `~22.7k` cold Turn-1 plugin tax.
4. **Hard Enforcement > Soft Prose:** Static types, `eslint.boundaries.mjs`, `pyproject.toml`, `Promptfoo` CI, `test_leakage_guard.py`, `scripts/verify-hygiene.sh` (`6` checks), managed Git `pre-commit` / `pre-push` hooks, and `.github/workflows/ci.yml` enforce quality deterministically.
5. **Static Append-Only Global Prefix:** [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) stays `<= 60` lines (`34` lines) with zero timestamps or volatile session state to keep prompt caches warm across Host `agy`, OpenBot Sandbox, and future Hermes profiles.
6. **90% Hardware Envelope With Explicit Warning Guards:** [scripts/resource-guard.sh](scripts/resource-guard.sh) maximizes workstation throughput (`< 80%` RAM: `2` disjoint jobs; `80-89%`: warn + throttle to `1`; `>= 90%`: block heavy spawns) while protecting Omarchy/Hyprland on `15 GiB` RAM.
7. **Harness-Agnostic Portability:** All rules, prompts, skills, schemas, and stack starters live in `core/`, cleanly separated from active `adapters/agy-openbot/` and future `adapters/hermes/`.

---

## 2. Layered Decomposition & Four-Bot Topology

### 2.1 Five Architectural Layers

| Layer | Name | Owned Files | Runtime Targets | Invariants |
|---|---|---|---|---|
| **L0** | **Runtime, CI & Containment** | [adapters/agy-openbot/openbot-sandbox](adapters/agy-openbot/openbot-sandbox), [scripts/resource-guard.sh](scripts/resource-guard.sh), [.github/workflows/ci.yml](.github/workflows/ci.yml) | `agy` binary + `systemd-run --user --scope` + GitHub Actions (`ubuntu-latest`) | Single zero-billing CLI (`agy`); `MemoryHigh=9G`, `MemoryMax=11G`, `TasksMax=768`; `resource-guard.sh` at boot + `80%` warn / `90%` block guard; CI runs isolated `100/100` benchmark on every push/PR |
| **L1** | **Global Rules & Principles** | [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md), [core/rules/PRINCIPLES.md](core/rules/PRINCIPLES.md) | `~/.gemini/AGENTS.md`, `~/.agents/PRINCIPLES.md` (+ OpenBot Sandbox) | Identical symlink in Host and Sandbox; `GLOBAL_AGENTS.md <= 60` lines; zero Nix store drift |
| **L2** | **Curated Skills, Subagents & Tiers** | [core/skills/manifest.json](core/skills/manifest.json), `core/skills/*`, `pstack/skills/*`, `pstack/agents/comment-sicko.md`, [config/pstack-models.md](config/pstack-models.md) | `~/.agents/skills/`, `~/.gemini/config/agents/`, `OpenBot/Agents/agent-*/.agents/skills/` | Exact `33` curated skills (`16` unmodified `pstack` + `17` authored `<= 180` lines) + preserved `grilling`; `0` name collisions; `0` bloated global plugins; Antigravity-only subagent tiers |
| **L3** | **MCPs, Telemetry & Anti-Bias Eval** | `second-brain` (`9` tools), `graphify` (`12` tools), [scripts/mine-transcripts.py](scripts/mine-transcripts.py), [scripts/eval-sandbox.sh](scripts/eval-sandbox.sh) | Host & Sandbox `agy` sessions + `/tmp/work-task-*` | Lean `<= 25` active MCP tools; secret-redacted transcript mining; neutrally named anti-bias eval sandboxes |
| **L4** | **Contracts, Design Constitution & Hooks** | `core/contracts/*`, `core/stacks/*`, [scripts/init-workspace.sh](scripts/init-workspace.sh), [scripts/verify-hygiene.sh](scripts/verify-hygiene.sh) | `<workspace>/AGENTS.md`, `DESIGN.md`, `handoff/*`, `docs/*`, `.git/hooks/{pre-commit,pre-push}` | Root `DESIGN.md` (`<= 120` lines), `BRIEF.md` (`<= 55` lines), `ROADMAP.md` (`<= 60` lines), advisory handoff/review checklists (non-enforced today), and automated Git `pre-commit` + `pre-push` hooks -> `verify-hygiene.sh` |

### 2.2 Portable Core vs. Runtime Adapters

| Subsystem | Portable Core (`core/`) | Active Adapter (`adapters/agy-openbot/`) | Future Adapter (`adapters/hermes/`) |
|---|---|---|---|
| **Rules & Prompts** | `config/GLOBAL_AGENTS.md`, `core/rules/PRINCIPLES.md`, `core/prompts/*.md` (`<= 2000` chars) | Symlinked to `~/.gemini/AGENTS.md` + pasted into OpenBot GUI | Copied to `~/.hermes/profiles/<role>/SOUL.md` |
| **Model Roster** | Dual-Tier Gemini: L1 `gemini-4-neon-xhigh` + L2 `gemini-pro-orchestrator` (`Orchestrator Carbon`) | [adapters/agy-openbot/bots.json](adapters/agy-openbot/bots.json) (mirrored to [openbot/bots.json](openbot/bots.json)) | `adapters/hermes/profiles/{orchestrator,swe,harness,ds}/config.prototype.yaml` |
| **Skills (`33` Curated)** | [core/skills/manifest.json](core/skills/manifest.json) (`5` groups, `4` role profiles) | Symlinked via `scripts/install.sh` (optional `agent-roles.json` per-bot scoping) | Copied via `cp -a` (`hermes-skills-safe` Docker mount compliance) |
| **Containment & Guards** | `resource-guard.sh`, `verify-hygiene.sh`, `eval-sandbox.sh`, JSON schemas | `openbot-sandbox` (`MemoryHigh=9G`, `MemoryMax=11G`) + `mine-transcripts.py` | Hardened `6144 MB` / `4 CPU` Docker + `dashboard.sessions: gateway` |

---

## 3. Component Contracts

| Component | Path | Inputs | Outputs / Side Effects | Failure Mode |
|---|---|---|---|---|
| **Symmetrical Installer** | [scripts/install.sh](scripts/install.sh) -> [adapters/agy-openbot/install.sh](adapters/agy-openbot/install.sh) | `config/`, `core/`, `pstack/`, `--dry-run`, `--isolate-host-plugins` | Symlinks `GLOBAL_AGENTS.md`, `PRINCIPLES.md`, `comment-sicko.md`, and `33` manifest skills to Host, Sandbox, and `OpenBot/Agents/agent-*`; isolates `vercel-plugin` & `data-agent-kit-plugin` | Non-zero exit (`set -euo pipefail`) on missing `SKILL.md` or invalid profile |
| **Workspace Scaffolder** | [scripts/init-workspace.sh](scripts/init-workspace.sh) | `<workspace-path> [--stack ts-react\|python-harness\|python-ds\|hybrid] [--dry-run]` | Creates `AGENTS.md`, `DESIGN.md`, `handoff/*`, `docs/{ROADMAP,FEATURE_MAP}.md`, stack configs (`eslint.boundaries.mjs`, `pyproject.toml`, `promptfoo.yaml`, `test_leakage_guard.py`), and managed Git `pre-commit` + `pre-push` hooks | Exit `1` on missing path or unknown stack |
| **Hardware Resource Guard** | [scripts/resource-guard.sh](scripts/resource-guard.sh) | Live `/proc/meminfo` & `/proc/loadavg` (`--json`, `--check-spawn`) | Emits `GREEN` (`< 80%` -> `max_concurrent=2`), `WARN` (`80-89%` -> `1`), or `BLOCKED` (`>= 90%` -> `0`) | Exit `3` on `--check-spawn` when RAM `>= 90%` or swap `>= 60%` |
| **Hygiene Gate** | [scripts/verify-hygiene.sh](scripts/verify-hygiene.sh) | `<git-repo-path> [--base <ref>] [--json]` | Runs `6` deterministic checks: whitespace/conflicts, sensitive files, code anti-cheat markers, lint/type suppressions, raw secrets, and path leaks / em dashes / `SKILL.md <= 250` lines | Exit `2` on any violation; exit `0` on `PASS` |
| **Hermes Graduation Adapter** | [adapters/hermes/install.sh](adapters/hermes/install.sh) | `core/`, `adapters/hermes/profiles/*` (`--dry-run`, `--force-graduate`) | Previews or provisions `4` Hermes profiles with `cp -a` skills and `SOUL.md` | Refuses live install (exit `2`) unless `--force-graduate` is passed post-`2027-01-09` |
| **Transcript Miner** | [scripts/mine-transcripts.py](scripts/mine-transcripts.py) | `--dir <brain-dir> [--limit N] [--json]` (read-only) | Secret-redacted summary of gate failures, non-zero exits, sandbox blocks, and user corrections | Exit `1` if directory does not exist |
| **Anti-Bias Eval Sandbox** | [scripts/eval-sandbox.sh](scripts/eval-sandbox.sh) | Optional `<fixture-dir>` | Creates `/tmp/work-task-XXXXXX` Git repo free of `eval`/`test`/`grade` tokens | Exit `1` if fixture directory is missing |
| **Smoke Benchmark** | [scripts/smoke-test-benchmark.sh](scripts/smoke-test-benchmark.sh) | Live Host, Sandbox, and ephemeral `/tmp` fixtures | Runs `25` weighted checks (`100` points) across `5` suites and prints `BENCHMARK SCORE: X / 100` | Exit `1` if score `< 100` |

---

<img src="docs/assets/end-to-end-workflow.svg" alt="End-to-end execution workflow: Discover and Grill, Resource Guard and Dispatch, Direct 1-Hop Build, Hygiene and L2-Isolated Verification-First Review, 1-Click Push" width="100%">

## 4. Runtime Control Flow & Boundaries

### 4.1 GUI vs. CLI Automation Boundary in OpenBot

- **OpenBot Desktop GUI owns:** Bot creation, deletion, model slug selection (`gemini-4-neon-xhigh` for `@orchestrator`; `gemini-pro-orchestrator` / `Orchestrator (Carbon)` for `@swe`, `@harness`, `@ds`), and system prompt binding inside `openbot.db` (event-sourced SQLite).
- **CLI (`scripts/install.sh`) owns:** Filesystem synchronization of `GLOBAL_AGENTS.md`, `PRINCIPLES.md`, `skills.json`, `comment-sicko.md`, `pstack-models.md`, and the `33` curated skills into Host, Sandbox, and every `OpenBot/Agents/agent-*/.agents/skills/` directory (respecting optional `agent-roles.json` scoping).

### 4.2 End-to-End Hybrid 2-Layer Execution Loop

1. **Validate-First Critique, Research & `intent-grill` (`@orchestrator`, `gemini-4-neon-xhigh`):** Inside one shared OpenBot channel bound to an empty folder (100% English-only), `@orchestrator` (Reality-Translator) automatically runs Dunning-Kruger critique + live external/technical research (`0` files written), then runs 1 compact `intent-grill` round (`2-4` options with real-world defaults). Killed ideas leave `0` files; confirming `yes` auto-detects the stack, runs `scripts/init-workspace.sh <dir> --stack <stack> --init-git`, and locks `handoff/BRIEF.md`, `DESIGN.md`, and `docs/ROADMAP.md`.
2. **Staged Single-Channel Dispatch:** Uses line-1 ownership headers (`[@user]`/`[@swe]`/`[@harness]`/`[@ds]`), `scripts/resource-guard.sh`, and **sequential single-L2 execution (`1` bot per turn) + Wave-1-First Merge** (merge verified Wave 1 PRs to `main` before Wave 2 branches consume them), enforcing OpenBot `0.92.0`'s hard single-workspace mutex via `channel_assign(..., resources: ["workspace:<abs-dir>"])` per `adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md`; manual parallel execution (`<= 2` disjoint slices) requires separate `git worktree` checkouts and passes the gates in [docs/WORKFLOW_STANDARD.md §3.4](docs/WORKFLOW_STANDARD.md#34-concurrency-policy-default-sequential--wave-1-first-merge-manual-worktree-exception-suspension--graduation).
3. **Autonomous Direct 1-Hop Execution (`@swe` / `@harness` / `@ds`, `gemini-pro-orchestrator`):** Implements `<= 400` net logic LoC on `feat/<slice>` inside one continuous context, runs domain-specific verification (`agent-browser` break-test, `Promptfoo` / `Inspect AI`, or 2x SHA-256 + counterfactual leakage guard), passes `comment-sicko` + `verify-hygiene.sh --base origin/main` (enforced by Git hooks), and sends an Evidence Bundle following the non-enforced `branch-handoff.schema.json` checklist.
4. **L2-Isolated Verification-First Review (`@orchestrator`, `gemini-4-neon-xhigh`, Risk-Escalated):** Audits Verification Artifacts before code prose (`verify-hygiene.sh`, `graphify get_pr_impact`, live runtime proof), writes `PASS` / `NEEDS_FIX` (`MAX_RETRIES=3`), audit mode & model, and every Tier 2/3 `graphify` query to `handoff/REVIEW.md` guided by the non-enforced `review.schema.json` checklist, updates `ROADMAP.md` & `FEATURE_MAP.md`, and saves durable strategic lessons to `second-brain` (escalate `> 200` LoC / architecture / security-adjacent to a new-thread pointer audit with fixed per-stack mandatory gates and `One-Way Door` to cross-vendor CLI read-only audit + 1-sentence human worst-case fear per [WORKFLOW_STANDARD.md §3.5](docs/WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)).
5. **Solo Evidence 1-Click Delivery & Evolution Path:** Presents a 1-Screen Headline Report (`30-60s` Tier 1, `~2-3m` Tier 2, `~5-10m` Tier 3); upon user approval after Touchpoint 2 live smoke, pushes `feat/<slice>`, runs CI, squash-merges into `main`, fast-forwards local `main`, and starts `intent-grill` for the next `TODO` slice. For the explicit hard-vs-advisory gate boundary, deferred `agent-roles.json` soft-enforcement debt, and the trigger-driven path from `Alternatif` to `Opsi 3`, see [docs/WORKFLOW_STANDARD.md](docs/WORKFLOW_STANDARD.md#3-enforcement-reality-accepted-trade-offs--evolution-path-alternatif---opsi-3).

### 4.3 Hermes Agent `v1.0.2+` Graduation Gate

Daily workflows remain 100% on `adapters/agy-openbot/` until all `6` empirical criteria in [adapters/hermes/MIGRATION_CHECKLIST.md](adapters/hermes/MIGRATION_CHECKLIST.md) pass after January 9, 2027 (provider permanence & privacy verdict, Hermes `v1.0.2+` headless gateway upgrade, `<= 15k` Turn-1 `/context` audit, `6 GiB` Docker + host MCP interop, `12`-invariant E2E proof, and archiving the standalone legacy `hermes-stack` repo).
