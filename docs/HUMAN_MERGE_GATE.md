# Solo Evidence Gate & Seamless OpenBot Delivery (`agent-stack` v3.1)

This protocol replaces the heavy external GitHub PR ceremony for **solo evidence-building projects** (no team, no paid production SLA).
Human product taste and ownership shift **upstream into Layer 1 `intent-grill`**, while post-build delivery stays **100% seamless inside OpenBot** via a 1-Screen Headline Evidence Report and 1-Click Push approval.

---

## 1. Two-Touchpoint Human Loop (Default Solo Evidence Mode)

Heavy manual diff reading after a slice is already written creates unnecessary context switching and ping-pong fatigue.
Instead, `agent-stack` v3.1 concentrates human judgment on the two highest-leverage moments strictly through `@orchestrator` (`User <-> L1`):

1. **Before Build (Touchpoint 1 - Layer 1 `intent-grill`, 1-2 min):**
   `@orchestrator` (`gemini-4-neon-xhigh`) silently runs `/reframe` and `/sharpen` over the upcoming slice in `docs/ROADMAP.md`, then presents 1 frontier round (`2-4` questions) where every option is real-world defensible and the recommended default matches proven best references.
   Replying **`yes`** dispatches the assigned Layer 2 branch (`@swe`, `@harness`, or `@ds` on `gemini-pro-orchestrator` / `Orchestrator (Carbon)`); overriding or interrupting re-sequences `docs/ROADMAP.md` cleanly.
2. **After `@orchestrator PASS` (Touchpoint 2 - 1-Screen Headline Report + 1-Click Push; Tiered Human Budget: `30-60s` Tier 1, `~2-3m` Tier 2 happy-path [`+1-2m` / `+2` switches per `NEEDS_FIX`], `~5-10m` Tier 3):**
   `@orchestrator` runs **L2-Isolated Verification-First Review** over the Layer 2 Evidence Bundle (guided by the non-enforced `branch-handoff.schema.json` checklist; escalating to a new-thread fresh-context pointer audit for Tier 2 or cross-vendor CLI read-only audit + 1-sentence human worst-case fear for Tier 3), writes `PASS` or `NEEDS_FIX`, audit mode & model, and every Tier 2/3 `graphify` query to `handoff/REVIEW.md`, updates `docs/ROADMAP.md` & `docs/FEATURE_MAP.md`, and presents a 1-screen Headline Report:
   - What changed (`diff_stat`, branch, `HEAD` SHA, target `<= 400` net logic LoC).
   - **Top finding caught & fixed during Verification-First audit** (keeps architectural instincts sharp without reading boilerplate).
   - **Live verification proof** (exact command outputs, `agent-browser` break-test screenshot, Promptfoo pass rate, or 2x SHA-256 dataset/report proof).
   - **1-Click Push Approval:** Approving authorizes pushing `feat/<slice>` (and when a repo-scoped `gh` PAT is configured, creating + squash-merging the PR and pulling `main`), then opening `intent-grill` for the next `TODO` slice.

---

## 2. Non-Negotiable Automated Safety Floor (Always On, Zero Human Friction)

1. **Pre-Review Hygiene Gate:** `scripts/verify-hygiene.sh --base origin/main` + Git `pre-commit` / `pre-push` hooks block anti-cheat markers (`skip`/`xfail`/`assert True`), lint/type suppressions, raw secrets, path leaks, em dashes, non-`origin` remotes, and direct pushes to `main`.
2. **L2-Isolated Verification-First Review & Risk Escalation (Advisory Checklist Today):** `@orchestrator` (`gemini-4-neon-xhigh`) records `PASS`, `audit_mode`, exact reviewer model, every Tier 2/3 `graphify` query, and reviewed commit SHA in `handoff/REVIEW.md`. Same-thread review is isolated from L2 builder logs (NOT fresh vs. Stage 2 planner); use `verify-hygiene.sh --base origin/main --json` to compute `audit_tier` (`net_logic_loc > 200` or sensitive `risk_paths`) deterministically, then escalate Tier 2 slices (after Thread A clears local gates) via **headless `agy -p` (`0` GUI switches)** or **GUI Thread B** (`~2-3m` happy-path, `+2` GUI switches per `NEEDS_FIX` with L2 fixes always in Thread A and Thread B reused for re-audit) using the zero-prose `handoff/FALSIFICATION_BRIEF.md` pointer (fixed per-stack mandatory gates, additive-only; ban `second-brain`; allow code-only `graphify` with every query logged), and `One-Way Door` slices to **cross-vendor CLI inside a disposable detached worktree** (`~5-10m` + 1-sentence human worst-case fear; emit review to stdout/`/tmp/`, verify clean main-checkout `git status --porcelain` & remove worktree BEFORE copying into `handoff/REVIEW.md` - see [WORKFLOW_STANDARD.md §3.5](WORKFLOW_STANDARD.md#35-risk-tiered-audit-policy--falsification-protocol)).
3. **Shared Contract Enforcement:** Recurring anti-patterns (`Count >= 2` in `handoff/GARDENING_QUEUE.md`) must be promoted into real executable tests/linters rather than staying prose-only.
4. **Hard Boundaries:** Bots never edit `.github/workflows/` or `pstack/`, never force-push, never use `--no-verify`, and never touch credentials, `.env`, or `openbot.db`.

---

## 3. Optional Upgrade Path (Paid / Team / Production Mode)

If a repository transitions to external paying users, multi-engineer teams, or regulated production data, flip `Execution Mode` in `handoff/BRIEF.md` from `Solo Evidence Mode` to `Team / Paid Production Mode`, protect `main` with mandatory external PR review, and apply boundary-file inspection (`2-3` critical files + CI green + manual GitHub merge).
For the full end-to-end operational manual and `One-Way Door` examples, see [GUIDEBOOK.md](GUIDEBOOK.md).
