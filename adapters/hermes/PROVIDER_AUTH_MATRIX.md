# Provider, Multi-Vendor Pairing & OAuth Matrix (`adapters/hermes/`)

Native Hermes Agent `v1.0.2+` execution preserves the exact **dual-tier Gemini** split (`@orchestrator` on `gemini-4-neon-xhigh` vs `@swe`/`@harness`/`@ds` on `gemini-pro-orchestrator` / `Orchestrator (Carbon)`) with `prompt_caching.cache_ttl: auto`, while keeping an optional secondary vendor fallback slot available when independent cross-vendor auditing is desired.
Items marked `PILOT` or `UNKNOWN` MUST be re-verified after **January 9, 2027** before running `adapters/hermes/install.sh --force-graduate`.

| Provider Track | Auth in Hermes | Privacy / Terms | Role Fit |
|---|---|---|---|
| **Google AI Ultra Official OAuth (`PILOT`, `2026-12-09` - `2027-01-09`)** | `hermes model` OAuth | **Unpaid Services terms** (prompts may be logged; strictly public/non-sensitive repos only) | `@orchestrator` (`gemini-4-neon-xhigh`) and `@swe`/`@harness`/`@ds` (`gemini-pro-orchestrator`, Orchestrator Carbon) on public repos during pilot; post-`2027-01-09` permanence is `UNKNOWN` |
| **OpenCode Go / Nous Portal (`ACTIVE`)** | Native Hermes provider + `hermes fallback` | Check current tier retention terms | Optional fallback slot if Google quota throttles during zero-billing public prototyping |
| **Paid Zero-Retention Developer APIs (Gemini / OpenAI / Anthropic API)** | `~/.hermes/.env` (never committed) | Commercial zero-training API terms | Required for confidential, client, commercial repos and unattended LLM cron |
| **ChatGPT Free / Go Codex OAuth** | Consumer OAuth | Tight interactive rate limits | **DISQUALIFIED** for autonomous multi-skill profiles |
| **Local Models (RTX 2050 `4 GB` VRAM)** | Local Ollama / `llama.cpp` | 100% offline/private | Insufficient for frontier multi-branch architecture or adversarial auditing |

## Hard Compliance Red Lines

- Never extract raw Antigravity OAuth tokens to proxy into Hermes (violates Google Antigravity Additional Terms Section 6).
- Never wrap `agy` inside Hermes; run `adapters/agy-openbot/` while on `agy` OAuth and graduate natively to `adapters/hermes/` once provider stability passes `MIGRATION_CHECKLIST.md`.
- Unattended `hermes cron` jobs may run ONLY deterministic scripts (`verify-hygiene.sh`, `resource-guard.sh`, `hermes security`) or paid API keys, never consumer OAuth loops.
