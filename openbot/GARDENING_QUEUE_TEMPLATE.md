# Codebase Gardening & Pattern Buffer Queue (`handoff/GARDENING_QUEUE.md`)

Do **not** patch systemic anti-patterns one-by-one reactively during feature work.
Append recurring shortcuts, footguns, or review comments (`@interrogator` / human sampling) to this buffer queue.
Review this queue periodically to eliminate the entire failure class once via **Hard Enforcement** (lint rule, compiler flag, import-graph boundary, or refactor).

## Buffer Queue

| Date | Pattern / Anti-Pattern Observed | Where Seen (Files / PRs) | Count | Proposed Hard Constraint (Lint / CI / Architecture) | Status |
|---|---|---|---|---|---|
| `YYYY-MM-DD` | `<e.g., agent added historical review comment>` | `<path/file>` | `1` | `<e.g., enforce comment ban or /no-comments in CI>` | `OPEN` |

## Promotion Rule ("Escape Code Review Land")

- Count `1`: log in queue; fix locally only if blocking correctness.
- Count `>= 2`: promote into a deterministic check (lint rule, type constraint, test, or CI failure) per `principle-encode-lessons-in-structure`, then mark `ENCODED`.
