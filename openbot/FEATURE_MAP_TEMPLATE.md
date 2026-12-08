# Feature Map (`docs/FEATURE_MAP.md`)

Maintain this map from the **real user's perspective** so verification skills (`/create-verification-skill`, `/maintain-verification-skill`) drive the real app or CLI without flailing.
Update this file in the same atomic PR whenever a route, command, shortcut, selector, or contract changes.

## 1. Local Launch & Health Check

- **Start command:** `<e.g., npm run dev / python -m app>`
- **Ready check:** `<e.g., curl -sf http://localhost:3000/health>`
- **Deterministic CLI wrapper (if any):** `<e.g., scripts/verify-cli.sh>`

## 2. User-Facing Surface Topology

| Feature / Flow | Entry Point (Route / CLI Command / Shortcut) | Key Selectors / Flags / State | Expected Observable Outcome |
|---|---|---|---|
| `<Core Flow 1>` | `<URL / CLI command>` | `<data-testid / CLI flag>` | `<Exact literal output or DOM state>` |
| `<Core Flow 2>` | `<URL / CLI command>` | `<data-testid / CLI flag>` | `<Exact literal output or DOM state>` |

## 3. Critical Edge Cases & Invariants

- **Failure / retry path:** `<How to reproduce and verify idempotency>`
- **State machine / concurrency invariant (candidates for `/statechart`):** `<List invariants that unit tests rarely reach>`
- **Forbidden regressions:** `<e.g., zero console errors, no duplicate rows, <16ms frame budget>`
