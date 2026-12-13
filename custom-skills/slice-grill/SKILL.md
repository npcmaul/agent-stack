---
name: slice-grill
description: "Pre-polish design options using /reframe and /sharpen before grilling the operator with a high-signal Design Tree (real-world best reference as default). Use before starting any greenfield kickoff, milestone, or next slice in docs/ROADMAP.md."
---

# Polished Pre-Slice & Kickoff Grill (`/slice-grill`)

Run this skill before writing production code for a new project, milestone, or next vertical slice.
Its purpose is to preserve the operator's personal product taste and control at **design time** without forcing them to invent requirements from scratch or sift through low-quality options.

## 1. Mandatory Silent Pre-Polish Pass (Before Asking Anything)

Never dump raw, unresearched questions on the operator.
Complete all four silent checks first:

1. **Inspect Facts Yourself:** Read `AGENTS.md`, `handoff/BRIEF.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `handoff/GARDENING_QUEUE.md`, and relevant source files first.
   Never ask the operator any question that can be answered by reading the repo or running a quick command.
2. **Apply the `/reframe` Lens:** Identify the exact expert domain terms and proven real-world reference systems that already solved this problem shape (for example, Jamovi for statistical UX, Linear for keyboard-first triage, Stripe for idempotent APIs).
   Use sharp domain vocabulary rather than vague prose.
3. **Apply the `/sharpen` Lens:** Ask what a top practitioner in this domain would include that the operator did not explicitly mention (edge cases, ergonomics, real-world defaults, or verifiable acceptance criteria).
   Separate **empirical/factual forks** (settle via a quick probe or `playbooks/prototype.md` throwaway sketch during Alexandr Wang Step 2) from **product/preference forks** (put only these to the operator).
4. **Enforce the Quality Floor (Zero Strawmen):** Every option you offer (`A`, `B`, `C`) MUST be genuinely strong, idiomatic, and proven in real-world software.
   Options must differ strictly on **operator taste, UX feel, workflow priority, or concrete tradeoff** - never "good choice vs weak filler".

## 2. Choose Depth by Mode

- **Pre-Slice Micro-Grill (Default before each slice in `docs/ROADMAP.md`):**
  Ask **1 compact frontier round of 2-4 questions** covering the concrete UX, real-world reference behavior, and scope boundaries for the upcoming slice (`<= 400` net logic LoC).
- **Project / Milestone Kickoff (Alexandr Wang Step 1-2):**
  Work the design tree across frontier rounds until all blocking product branches are settled.
  If a novel `0 -> 1` interaction or architecture fork has no clear precedent, propose running `playbooks/prototype.md` (`principle-exhaust-the-design-space`, 2-3 throwaway variants behind one switcher) before locking `docs/ROADMAP.md` via `playbooks/multi-phase-plan.md`.

## 3. Output Format (One-Word Default Acceptance + Clean Override)

Present every settled-prerequisite frontier question in one round using this exact structure:

```markdown
### Slice Grill: `<slice-id>` - `<slice-title>`
- **Real-World Benchmark:** `<reference system / standard>`
- **Scope Guard:** `<= 400` net logic LoC | Next in `docs/ROADMAP.md`

❓ **Q1** - **<Decision Title>** *(Ref: <real-world system / expert term>)*
- **A (Real-World Default):** <polished option 1 + concrete UX/engineering effect>
- **B:** <equally strong alternative + concrete tradeoff>
- **C (Optional):** <third strong alternative if genuinely distinct>
➡️ **Default (`A`):** <1-sentence rationale tied to real-world best reference>

---

❓ **Q2** - **<Decision Title>** *(Ref: <real-world system / expert term>)*
- **A (Real-World Default):** <polished option 1>
- **B:** <equally strong alternative>
➡️ **Default (`A`):** <1-sentence rationale>

Reply **`yes`** to execute with all defaults, override specific picks (e.g., `Q1: B, Q2: yes`), or interrupt with a new idea to adjust `docs/ROADMAP.md`.
```

## 4. Handling Operator Replies & Mid-Stream Interrupts

- **`yes`:** Lock all recommended real-world defaults immediately and begin execution under `/poteto-mode`.
- **Overrides (`Q1: B, Q2: A`):** Lock the operator's chosen branch; only ask a follow-up round if an override opens a genuinely new downstream branch.
- **Interrupt / New Idea:** Update `docs/ROADMAP.md` (insert, reorder, or split slices) first, confirm the revised slice order briefly, then proceed cleanly without losing momentum.
- **Hard Stop:** Do not modify production source files until the operator confirms the frontier round.
