# Human Merge Gate & Active Mastery Protocol (`agent-stack` Model 2)

This document defines the canonical human review procedure executed on GitHub before merging any agent-opened Pull Request into a protected `main` branch.
Under Model 2 (Feature Branch PR + Repo-Scoped Fine-Grained PAT + Protected `main`), `@poteto` builds on `feat/<slice>`, `@interrogator` runs an independent cross-family audit into `handoff/REVIEW.md`, and `@poteto` opens a PR and monitors CI until green.
The human engineer owns the final `One-Way Door` merge decision.

---

## 1. Why This Protocol Exists (Empirical Basis)

Passive approval of AI-generated pull requests causes two documented failure modes: silent logic or boundary regressions and developer skill atrophy.

- **Active Comprehension Prevents Skill Atrophy:** A randomized controlled trial on AI-assisted coding (Shen & Tamkin, Jan 2026, *How AI Impacts Skill Formation*) found that passive delegation lowered debugging and conceptual mastery by `17%` (`50%` vs `67%`, and `< 40%` for wholesale delegation), while active conceptual questioning and verification preserved `65%+` mastery.
- **Cognitive Ceiling on PR Size:** Empirical code-review data (SmartBear/Cisco study of 2,500 reviews / 3.2M LoC, Google Engineering Practices, and Bacchelli & Bird at Microsoft) shows defect detection and change understanding drop steeply above `200-400` lines of logic.
- **Green CI Is Not a User Verdict:** Following upstream `pstack` ([shipping.md](../pstack/skills/poteto-mode/playbooks/shipping.md)), passing automated checks and a bot review do not prove real user behavior; you own every line that lands on `main`.

---

## 2. Entry Preconditions & PR Size Tiers

Do not start human review until all automated gates are green:

1. Required GitHub Actions CI checks (`hygiene`, lint, typecheck, unit/integration tests, build) are green on the PR head commit.
2. `handoff/REVIEW.md` records `@interrogator` verdict `PASS` for the current diff.
3. The PR body follows [openbot/PULL_REQUEST_TEMPLATE.md](../openbot/PULL_REQUEST_TEMPLATE.md) (aligned with `pstack` `opening-a-pr.md`) and includes concrete Verification Artifacts plus a `Review Focus` section.

Scale review time strictly to net logic diff size (excluding lockfiles, generated assets, and test fixtures):

| Tier | Net Logic Diff | Target Review Budget | Action |
|---|---|---|---|
| **Small** | `<= 100` LoC | `3-5` min | Run the 4-Step Active Review Loop at light depth. |
| **Standard** | `101-400` LoC | `10-15` min | Run the full 4-Step Active Review Loop before merging. |
| **Oversized** | `> 400` LoC | **Reject / Split** | Do not speed-read; request splitting into stacked atomic PRs unless justified in `## Scope`. |

---

## 3. The 4-Step Active Review Loop (Before Clicking Merge)

Execute these four steps in order directly from the GitHub PR UI and your local checkout:

### Step 1 - Audit Failure History First (`handoff/REVIEW.md`)
Read what `@interrogator` flagged in Round 1 (if any) and verify how Round 2 fixed the root cause rather than patching a symptom.
Real bugs caught and fixed during adversarial review carry the highest engineering and learning signal in the PR.

### Step 2 - Trace Boundaries, Not Every Line (`Files changed`)
Skip mechanical boilerplate and inspect only the `2-3` boundary files listed under `## Review Focus`:
1. **External contracts & schemas:** strict validation (`extra="forbid"`, input parsing, privacy/auth isolation).
2. **Core logic or state transitions:** concurrency, cancellation, idempotency, and error paths (AI frequently handles happy paths well while missing teardown or edge cases).
3. **One adversarial regression test:** verify the test asserts literal observable behavior rather than mocking internals or checking tautologies.
4. **New dependencies:** confirm any added package is real, necessary, and license-compatible.

### Step 3 - Adversarial Live Smoke (60 Seconds)
Run the real artifact locally (app, CLI, or endpoint) as an actual user and deliberately try to break the new behavior: test one happy path and one hostile or edge-case input (invalid values, rapid cancel/retry, missing fields, or boundary limits).

### Step 4 - Active Ownership Check (Invariant Question + 2-Sentence Recall)
Do not rely on passively reading an AI summary.
Answer the `1` concrete invariant/failure question in `## Review Focus`, then pass the **2-Sentence Ownership Test** without looking at the diff:
- What changed and what invariant keeps it safe?
- What breaks if this PR is reverted or its core assumption fails?

If you cannot answer cleanly, run `/how`, `/why`, or `/teach <concept>` in `agy` (or log a 3-line note in `second-brain`) before clicking **Merge**.

---

## 4. Explicit Do-Not-Merge Triggers

Hold or request changes on the PR if any condition below is true:

- Any CI check is red, skipped, or failing intermittently (fix flaky tests on a branch instead of re-running blindly).
- Net logic diff exceeds `400` LoC without an explicit split rationale.
- Verification Artifacts are missing, mocked-only, or stale relative to the latest commit SHA.
- Any anti-cheat marker, lint/type suppression, raw secret, or unapproved `.github/workflows/` edit appears in the diff.
- You fail the 2-Sentence Ownership Test.

---

## 5. Anti-Atrophy Cadence (Per Milestone)

To keep hands-on debugging and implementation reflexes sharp while working with autonomous agents:

- Enforce **1 slice = 1 atomic PR** (never batch multiple slices into a single merge).
- At the end of every milestone, execute **1 small manual engineering task** yourself (for example, resolving a `GARDENING_QUEUE.md` item, removing a legacy suppression, or writing a targeted regression/property test) before kicking off the next milestone.
