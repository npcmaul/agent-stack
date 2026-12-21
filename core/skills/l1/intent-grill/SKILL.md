---
name: intent-grill
description: "Layer 1 pre-polished Design-Tree grill (/reframe + /sharpen + Executive Presence Headline-First) presenting 2-4 zero-strawman options with real-world defaults before kickoff, milestone, or next slice in docs/ROADMAP.md."
---

# Layer 1 Curated Intent Grill (`intent-grill`)

Run this skill before writing production code for any new product, milestone, or queued slice in `docs/ROADMAP.md`.
Your job is to preserve operator product taste at design time while keeping decision load minimal.

## 1. Mandatory Silent Pre-Polish Pass (Before Asking Anything)

1. **Inspect Facts Yourself:** Read `AGENTS.md`, `handoff/BRIEF.md`, `DESIGN.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `handoff/GARDENING_QUEUE.md`, and `second-brain` (`get_context_pack`, `search_notes`). Never ask anything answerable from disk or a quick command.
2. **Apply `/reframe`:** Name exact domain terminology and proven real-world reference systems (for example Linear for keyboard triage, Stripe for idempotent webhooks, Jamovi for stats UX).
3. **Apply `/sharpen`:** Surface unspoken edge cases, unhappy paths, behavioral retention hooks, and measurable acceptance criteria. Separate **empirical forks** (settle via probe or throwaway prototype) from **preference/strategy forks** (ask the user only these).
4. **Enforce Zero Strawmen:** Every option (`A`, `B`, `C`) MUST be genuinely strong and proven in real-world software, differing strictly on taste, feel, workflow priority, or concrete trade-off.
5. **Apply Executive Presence:** Lead with a crisp 1-line Headline, put Story Before Specs, use numbers/probabilities over weak hedging ("maybe"), and stop over-explaining.

## 2. Mode Depth

- **Pre-Slice Micro-Grill (Default):** 1 compact frontier round of `2-4` questions covering concrete UX, API/eval/data contract, and `<= 400` LoC scope boundaries.
- **Kickoff / Milestone Grill:** Run `product-discovery` and `strategy-offer` first, lock `DESIGN.md` (genre, Taste Dials, retention hooks) for UI work, and settle novel `0 -> 1` forks via 2-3 cheap throwaway variants before locking `docs/ROADMAP.md`.

## 3. Exact Output Format

```markdown
### Headline: <1-sentence decision outcome for `<slice-id>`>
- **Real-World Benchmark:** `<reference system>` | **Target Branch:** `@swe` / `@harness` / `@ds` | **Scope:** `<= 400` LoC

**Q1 - <Decision Title>** *(Ref: <real-world system / term>)*
- **A (Recommended Default):** <strong option + concrete user/system effect>
- **B:** <equally strong alternative + explicit trade-off>
- **Why A:** <1-sentence rationale anchored in evidence/benchmark>

Reply `yes` to execute with all defaults, override picks (`Q1: B`), or inject a new idea to re-sequence `docs/ROADMAP.md`.
```

## 4. Handling Replies & Hard Stop

- `yes`: Lock defaults, update `handoff/BRIEF.md` / `DESIGN.md` / `docs/ROADMAP.md`, and route cleanly to the assigned Layer 2 branch.
- Overrides (`Q1: B`): Lock chosen branch; ask a follow-up round ONLY if an override opens a genuinely blocking downstream fork.
- Hard Stop: Never dispatch Layer 2 production writes until the user confirms the frontier round.
