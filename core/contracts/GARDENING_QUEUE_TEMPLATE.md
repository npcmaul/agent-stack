# Codebase Gardening & Pattern Buffer Queue (`handoff/GARDENING_QUEUE.md`)

Do **not** patch systemic anti-patterns one-by-one reactively during feature work.
Append recurring shortcuts, nuanced API misuse, `[HANDOFF_FRICTION]` (Opsi 3 triggers), `[SERIAL_BOTTLENECK]` (parallel triggers), `[AUDIT_FRICTION]` (audit-tier triggers), `[SKILL_SCOPE_DRIFT]` (`agent-roles.json` triggers in `docs/WORKFLOW_STANDARD.md`), or review comments (`@orchestrator` / human sampling) to this buffer queue.
Supplement manual tagging with `python3 <agent-stack-dir>/scripts/mine-transcripts.py --limit 20` so repeated failures do not go unlogged due to self-reporting fatigue.
Because leftover tech debt acts as a template that future agents copy like weeds, every promoted pattern must pass **both** hard-enforcement steps: block new occurrences with an actionable lint rule, then sweep and delete all old occurrences in the same wave.

## Buffer Queue

| Date | Pattern / Anti-Pattern Observed | Where Seen (Files / PRs) | Count | Proposed Actionable Lint / Boundary Rule | Status |
|---|---|---|---|---|---|
| `YYYY-MM-DD` | `<e.g., agent added @ts-ignore or imperative timer hack>` | `<path/file>` | `1` | `<e.g., ban suppression with root-cause fix message>` | `OPEN` |

## Two-Step Promotion Lifecycle (Lauren Tan V5)

- `OPEN` (`Count == 1`): logged in queue; fix locally only if blocking correctness.
- `LINT_BLOCKED` (`Count >= 2`): encode an actionable lint/compiler/boundary check that blocks **new** occurrences and instructs the agent how to fix the root cause.
- `WEEDED` (Done): sweep and delete **all old occurrences** from the repository so no stale anti-pattern survives for future agents to imitate.
