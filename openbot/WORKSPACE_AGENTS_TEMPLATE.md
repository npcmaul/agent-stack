# Project Agent Contract (`backnotprop/pstack` + OpenBot 2-Bot `agy`)

## 1. Two-Layer Workflow

1. **Strategic Layer (Pre-Execution, in `second-brain`):**
   - Capture scope in `handoff/BRIEF.md`: One-Line Sanity Check, measurable outcome metric, explicit kill criterion, and AI Project Health Scorecard Gates A-H (PoC minimum: A, B, C + Block 1).
2. **Execution Layer (In-Repo, Unmodified `backnotprop/pstack`):**
   - Execute strictly with unmodified `pstack` (`/poteto-mode`, 60 skills, 24 principles, `/architect`, `/tdd`, `/correct`, `/statechart`, `/interrogate`, `/no-comments`).
   - Map Cursor tool idioms to `agy` via `pstack/docs/harness/antigravity.md`.

## 2. OpenBot 2-Bot Pipeline (100% `agy`, Cross-Family)

- `@poteto` (`claude-sonnet-5-5-high` / `claude-opus-5-5-high`): primary `poteto-agent` owning research, architecture, implementation, runtime proof, and cleanup in one continuous context.
- `@interrogator` (`gemini-4-neon-xhigh`): fresh-context cross-family adversarial reviewer running `/interrogate`, `/blast-radius`, `/correct`, `comment-sicko`, and `/unslop`, writing `PASS` or `NEEDS_FIX` to `handoff/REVIEW.md`.

## 3. Host Guardrails

- **15 GiB RAM Turn-Taking:** Only one bot runs heavy builds or test suites at a time; hand off sequentially via `@mention`.
- **Circuit Breaker (`MAX_RETRIES=3`):** Stop after 3 consecutive failures on the same gate and escalate raw error evidence.
- **Anti-Cheating:** Never delete tests, inject skip/xfail markers, or weaken assertions.
- **Strict Sandbox:** Stay inside this project workspace; never read or print `.env` secrets or host credentials.
