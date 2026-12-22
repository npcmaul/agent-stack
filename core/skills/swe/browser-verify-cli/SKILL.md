---
name: browser-verify-cli
description: "Token-lean live browser verification and break-testing using vercel-labs/agent-browser CLI (or playwright-cli fallback). Uses compact @ref snapshots (82-93% lower token cost than playwright-mcp), intentional break-testing (offline/empty/error/Undo), and strictly 1 final screenshot."
---

# Token-Lean Live Browser Verification & Break-Testing (`browser-verify-cli`)

Verify UI behavior on the real rendered application using CLI tools (`agent-browser` primary, `playwright-cli` fallback for Firefox/WebKit).
**Never install or loop over `playwright-mcp`** (its `13.7k-17k` tool schemas and `15k`-token DOM dumps exhaust context windows within 10 steps).

## 1. Compact Snapshot-First Verification Loop

1. Boot the app deterministically using the exact start & ready-check command in `docs/FEATURE_MAP.md` (verify single-process RAM via `resource-guard.sh`).
2. Inspect pages via compact **`@ref` accessibility snapshots** (`~200-400` tokens per page) instead of full HTML dumps or repeated vision screenshots:
   - `agent-browser open <url>`
   - `agent-browser snapshot -i` (interactive elements with compact `@e1`, `@e2` refs)
   - `agent-browser click @e1` / `fill @e2 "..."`
   - `agent-browser errors` / `console` (assert **zero** uncaught console errors or 5xx responses).
3. Close the browser session cleanly after verification so zero orphan Chromium processes leak RAM on this `15 GiB` workstation.

## 2. Mandatory Break-Test Protocol (`principle.md` Section 9)

Never verify only the happy path. Intentionally break the live app and confirm graceful recovery:
1. **Happy Path + Reversibility:** Execute primary user flow, mutate state, click **Undo**, and verify state & `aria-live` announcement revert accurately.
2. **Empty State:** Load with zero records and verify human copy + actionable next-step button (no blank dead end).
3. **Network / API Error State:** Simulate failed fetch / offline route and verify diagnostic message + working **Retry** / fallback recovery.
4. **Responsive Check:** Verify both desktop (`1440x900`) and mobile (`375x812`) viewports have zero horizontal overflow or overlapping controls.

## 3. Single Final Visual Screenshot (Vision Token Discipline)

- Do **not** feed vision screenshots back on every micro-edit.
- Capture **1 final desktop screenshot** (plus 1 mobile screenshot for landing/mobile-first views) ONLY after all snapshot checks, console checks, and break-tests pass, and attach its path to the Evidence Bundle (guided by the `branch-handoff.schema.json` advisory checklist) for `@orchestrator` Verification-First review.
