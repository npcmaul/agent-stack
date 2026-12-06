# Project Agent Contract (`pstack` + OpenBot `agy` Multi-Bot)

## 1. Two-Layer Workflow

1. **Strategic Layer (Pre-Execution, in Second Brain):**
   - One-Line Sanity Check (what we build, decision/workflow changed, outcome metric + kill criterion).
   - Alexandr Wang 4-Step Framework (Memo -> Fast PoC -> Harden -> Make It Memorable).
   - AI Project Health Scorecard Gates A-H (PoC minimum: A, B, C + Block 1; Production: all A-H `GREEN`).
2. **Execution Layer (In-Repo, Unmodified `pstack`):**
   - Once a slice passes the Strategic Layer, execute strictly with unmodified `pstack` (`/poteto-mode`, playbooks, 23 principles, `/architect`, `/tdd`, `/interrogate`, `/create-verification-skill`).

## 2. Multi-Bot `agy` Pipeline (100% `agy`, Model-Differentiated)

- `@pstack-orchestrator` (`agy`, `gemini-pro-orchestrator-neon`): routes Strategic handoffs into `/poteto-mode` and coordinates turn-taking.
- `@pstack-architect` (`agy`, `claude-opus-5-5-high`): runs `/architect`, `/how`, `/why`, and authors `handoff/TASK_PROMPT.md`.
- `@pstack-builder` (`agy`, `claude-sonnet-5-5-high`): runs `/tdd` + implementation and writes verification evidence to `handoff/BUILD_REPORT.md`.
- `@pstack-reviewer` (`agy`, `gemini-4-neon-xhigh`): runs fresh-context `/interrogate` + `comment-sicko` and writes `PASS` or `NEEDS_FIX` to `handoff/VALIDATION_REPORT.md`.

## 3. Host Guardrails

- **15 GiB RAM Turn-Taking:** Only one heavy bot runs builds or test suites at a time; hand off sequentially via `@mention`.
- **Circuit Breaker (`MAX_RETRIES=3`):** Stop after 3 consecutive failures on the same gate and escalate raw error evidence.
- **Anti-Cheating:** Never delete tests, inject skip/xfail markers, or weaken assertions.
- **Strict Sandbox:** Never read or modify files outside this project workspace or print `.env` secrets.
