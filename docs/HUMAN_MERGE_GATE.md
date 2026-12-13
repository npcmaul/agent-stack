# Solo Evidence Gate & Seamless OpenBot Delivery (`agent-stack` v2.3.0)

This protocol replaces the legacy 15-minute external GitHub PR review ceremony for **solo evidence-building projects** (no team, no paid production SLA).
Human product taste and ownership shift **upstream into Pre-Slice `/slice-grill`**, while post-build delivery stays **100% seamless inside OpenBot** via a 1-Screen Evidence Report and 1-Click Push approval.

---

## 1. Why Shift Human Touchpoints Upstream (Default Solo Evidence Mode)

Heavy manual diff reading after a slice is already written creates unnecessary context switching out of OpenBot and causes ping-pong fatigue.
Instead, `agent-stack` v2.3.0 concentrates human attention on the two highest-leverage moments inside one OpenBot thread:

1. **Before Build (Touchpoint 1 - Pre-Slice `/slice-grill`, 1-2 min):**
   `@poteto` silently runs `/reframe` and `/sharpen` over the upcoming slice in `docs/ROADMAP.md`, then presents 1 frontier round (2-4 questions) where every option is real-world defensible and the recommended default (`➡️`) matches proven real-world best references.
   Replying **`yes`** moves immediately; overriding (`Q1: B`) or interrupting with a new idea keeps your personal product touch on every slice.
2. **After `@interrogator PASS` (Touchpoint 2 - 1-Screen Evidence Report + 1-Click Push, 30-60 sec):**
   `@poteto` posts a compact 1-screen report inside OpenBot:
   - What changed (`diff_stat`, branch, `HEAD` SHA, target `<= 400` net logic LoC).
   - **Top finding caught & fixed by `@interrogator`** (keeps your architectural instincts sharp without reading boilerplate).
   - **Live verification proof** (exact command results + live app URL or screenshot for a quick 30-60s visual sanity glance).
   - **1-Click Push Approval:** Clicking Approve lets `@poteto` push `feat/<slice>` (and when a repo-scoped `gh` PAT is configured, create + squash-merge the PR and fast-forward `main`), then **immediately open `/slice-grill` for the next `TODO` slice in `docs/ROADMAP.md`**.

---

## 2. Non-Negotiable Automated Safety Floor (Always On, Zero Human Friction)

Removing heavy manual PR bureaucracy never lowers code quality because deterministic gates stay strictly enforced:

1. **Pre-Review Hygiene Gate:** `scripts/verify-hygiene.sh --base origin/main` + Git `pre-commit` / `pre-push` hooks block anti-cheat markers (`skip`/`xfail`/`assert True`), lint/type suppressions, raw secrets, non-`origin` remotes, and direct pushes to `main`.
2. **Cross-Family Adversarial Audit:** `@interrogator` (`gemini-4-neon-xhigh`, fresh context) must record `PASS` matching the exact current `HEAD` SHA in `handoff/REVIEW.md` and directly mark `PASS` in `docs/ROADMAP.md` and `docs/FEATURE_MAP.md`.
3. **Shared Contract Enforcement:** Recurring anti-patterns (`Count >= 2` in `handoff/GARDENING_QUEUE.md`) must be promoted into real executable tests/linters rather than staying prose-only.
4. **Hard Boundaries:** Bots never edit `.github/workflows/`, never force-push, never use `--no-verify`, and never touch credentials or `.env`.

---

## 3. Optional Upgrade Path (If a Future Project Becomes Paid / Team / Production)

Heavy external GitHub PR reviews are **not required** for solo evidence projects.
If a future repository transitions to external paying users, multi-engineer teams, or regulated production data, simply flip `Execution Mode` in `handoff/BRIEF.md` from `Solo Evidence Mode` to `Team / Paid Production Mode`, protect `main` with mandatory external PR review, and apply boundary-file inspection (`2-3` critical files + CI green + manual GitHub merge).
