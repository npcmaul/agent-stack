# Changelog

## Unreleased

- Added a Visual Explainer figure set (single-version 1920x1080 SVGs with real brand logos) under `docs/assets/`: five-layer hero and architecture, end-to-end workflow, 2-bot roster, sync and symmetry, hygiene and safety gates, and the benchmark scoreboard, embedded in the README sections they describe (workflow also in `ARCHITECTURE.md`).

## 2.0.0 - 2026-12-07

- Switched vendored upstream from `ahmedbenaw/pstack` (`0.15.2`, 47 skills) to [`backnotprop/pstack`](https://github.com/backnotprop/pstack) (60 skills, adding `correct`, `statechart`, `create-formal-verification-skill`, `maintain-formal-verification-skill`, `poteto-help`, `benchmark-checklist`, `no-prose`, `reframe`, `sharpen`, `in-your-own-words`, `ketchup`, `ketchup-video`, `principle-explain-the-number`, plus native `docs/harness/antigravity.md`).
- Simplified OpenBot roster from 4 bureaucratic bots to 2 bots aligned with Lauren Tan's real `pstack` design: `@poteto` (`claude-sonnet-5-5-high`) + `@interrogator` (`gemini-4-neon-xhigh`).
- Added single-track [config/GLOBAL_AGENTS.md](config/GLOBAL_AGENTS.md) synced identically to Host `~/.gemini/AGENTS.md` and OpenBot Sandbox `~/Work/openbot-sandbox/home/.gemini/AGENTS.md`.
- Updated [config/pstack-models.md](config/pstack-models.md) to valid Antigravity `invoke_subagent` tiers (`inherit-parent`, `pro`, `flash`) per `pstack/docs/harness/antigravity.md`, synced to `~/.agents/pstack-models.md` (with `~/.pstack/models.md` compatibility link).
- Wired `pstack/agents/comment-sicko.md` into `~/.gemini/config/agents/comment-sicko.md` (host and sandbox) for native `/no-comments` subagent support.
- Updated `scripts/install.sh` to break legacy Nix `~/.gemini/AGENTS.md` and `skills.json` symlinks, remove 4 overlapping legacy Nix skills (preserving `grilling`), and deduplicate `omarchy*` symlinks.
- Added `scripts/init-workspace.sh` (with `handoff/BRIEF.md` template) and `scripts/verify-hygiene.sh` (deterministic anti-cheat + secret hygiene gate).

## 1.0.1 - 2026-12-06

- Updated `scripts/install.sh` to automatically symlink all 47 `pstack` skills into every per-agent OpenBot directory (`OpenBot/Agents/agent-*/.agents/skills/`) while preserving OpenBot built-in skills.
- Documented the OpenBot GUI vs CLI automation boundary (`openbot.db` event-sourcing vs filesystem skill syncing) in `docs/OPENBOT_SETUP.md`.
- Added `docs/PERSONAL_PREFERENCES.md` separating permanent personal taste from retired legacy `dotfiles` scaffolding.

## 1.0.0 - 2026-12-06

- Initialized standalone `npcmaul/agent-stack` repository replacing legacy `npcmaul/dotfiles` agent workflow (legacy `dotfiles` preserved untouched).
- Vendored unmodified `ahmedbenaw/pstack` v1.2.0.
