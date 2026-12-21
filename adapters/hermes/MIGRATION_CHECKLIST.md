# Hermes Agent v1.0.2+ Migration & Graduation Checklist

`agent-stack` v3.1 keeps 90% of assets inside harness-agnostic `core/`.
Do **not** switch daily engineering off `adapters/agy-openbot/` until **all 6 gates** pass empirically:

1. **Post-`2027-01-09` Provider & OAuth Verdict:** Confirm Google AI Ultra Hermes OAuth permanence, quota, and privacy terms plus a distinct second vendor slot (Claude/GPT/OpenCode Go) preserving Layer 1 (`Gemini`) vs Layer 2 (`Claude`/`GPT`) cross-family auditing. Never send confidential or client repositories over Unpaid Services OAuth pilots.
2. **Hermes Runtime Upgrade:** Upgrade local Hermes (`v0.23.6` -> `v1.0.2+` Olympus) and confirm headless `dashboard.sessions: gateway` (zero Electron Desktop GUI RAM overhead).
3. **Empirical `/context` Token Audit:** Run `bash adapters/hermes/install.sh --dry-run`, provision test profiles via `cp -a`, and confirm each profile (`15-20` skills + `second-brain`/`graphify` MCP) stays `<= 15k` Turn-1 tokens with active `prompt_caching.cache_ttl: auto` hits.
4. **Hardened `6 GiB` Docker + Host MCP Interop:** Pre-pull `nousresearch/hermes-sandbox:desktop`, verify `6144 MB` / `4` CPU container passes `hermes-skills-safe` (`cp -a` non-symlink skills), and confirm host-side `second-brain` & `graphify` stdio MCPs run without credential mounts.
5. **Cross-Vendor 12-Invariant E2E Proof:** Run the isolated `/tmp/agent-bench-*` multi-branch suite natively through Hermes `@orchestrator` -> `@swe`/`@harness`/`@ds` validating `core/contracts/branch-handoff.schema.json`, `review.schema.json`, and `scripts/resource-guard.sh` (`80%` warn / `90%` cap).
6. **Net Subtraction Switchover:** Freeze `adapters/agy-openbot/` and archive the legacy standalone `hermes-stack` repo so active maintained stacks remains strictly `1`.
