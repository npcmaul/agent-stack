---
name: intent-grill
description: "Layer 1 Validate-First auto-pipeline (Dunning-Kruger critique + live research -> /reframe + /sharpen Design-Tree grill with 2-4 zero-strawman options -> auto-scaffold with --init-git only after confirmation)."
---

# Layer 1 Validate-First Critique & Intent Grill (`intent-grill`)

Trigger automatically with zero workflow commands whenever `! -f handoff/BRIEF.md` (empty greenfield project directory) OR the user pitches a major new raw product/feature idea mid-project.
All outputs MUST be **100% English-only** with plain dashes (`-`).

## 1. Mandatory Pre-Grill Pass: Critique & Live Research (Zero Files Created)

1. **Inspect Local State First:** Check whether `handoff/BRIEF.md`, `DESIGN.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, and `handoff/GARDENING_QUEUE.md` exist, and query `second-brain` (`get_context_pack`, `search_notes`). Never ask anything answerable from disk or a quick probe.
2. **Reality-Translator Dunning-Kruger Critique:** Treat the user's raw idea as a visionary hypothesis, never an unquestionable order. Immediately attack weak premises using `core/rules/PRINCIPLES.md` (`5-Part Problem Filter`, `Opposites Game`, `15 GiB RAM` / `4 GB VRAM` limits, economic viability, technical feasibility).
3. **Autonomous Live External & Technical Research:** Before asking questions, run real external/technical research (existing competitors, 1-3 star review gaps, existing manual workarounds, library/runtime limits) to ground every recommendation in facts rather than guesses.
4. **Zero-Junk Invariant:** Do **NOT** create directories, `BRIEF.md`, `.git`, or scaffold files during critique or research. If the idea is killed here, leave `0` files on disk.

## 2. Silent `/reframe` + `/sharpen` & Frontier Grill

1. Read `~/.agents/skills/reframe/SKILL.md` and `~/.agents/skills/sharpen/SKILL.md` on-demand via `read_file`.
2. Separate **empirical forks** (settle via research or throwaway probe) from **preference/strategy forks** (ask the user only these).
3. Enforce **Zero Strawmen:** Every option (`A`, `B`, `C`) MUST be genuinely strong and real-world defensible, differing strictly on taste, feel, workflow priority, or concrete trade-off.
4. Present **1 compact round (`2-4` questions)** using Executive Presence (Headline First, Story Before Specs, probabilities/data over hedging).

```markdown
[@user]
### Headline: <1-sentence critique verdict & decision outcome for `<project-or-slice>`>
- **Critique & Research Verdict:** `<key premise risks + verified competitors/constraints>`
- **Real-World Benchmark:** `<reference system>` | **Target Branch:** `@swe` / `@harness` / `@ds` | **Detected Stack:** `ts-react` | `python-harness` | `python-ds` | `hybrid`

**Q1 - <Decision Title>** *(Ref: <real-world system / term>)*
- **A (Recommended Default):** <strong option + concrete user/system effect>
- **B:** <equally strong alternative + explicit trade-off>
- **Why A:** <1-sentence rationale anchored in research/benchmark>

Reply `yes` to confirm all defaults and auto-scaffold, override picks (`Q1: B`), or `kill` to abandon with 0 files created.
```

## 3. Handling Replies & Validate-First Auto-Scaffold

- **`kill` / abandoned:** Stop cleanly with `0` files created in the project directory.
- **`yes` or confirmed overrides (`Q1: B`):**
  1. If `! -f handoff/BRIEF.md`, automatically run `bash ~/Projects/github/npcmaul/agent-stack/scripts/init-workspace.sh <project-dir> --stack <detected-stack> --init-git` (creating `.git` on `main`, `pre-commit`/`pre-push` hygiene hooks, contracts, and stack starters).
  2. Lock `handoff/BRIEF.md` (`<= 55` lines), `DESIGN.md` (`<= 120` lines if UI), and `docs/ROADMAP.md` (`<= 60` lines), then commit initial contracts on `main`.
  3. Dispatch strictly **1** Layer 2 branch per turn using line-1 tag `[@swe]` / `[@harness]` / `[@ds]`.
- **Hard Stop:** Never scaffold or dispatch Layer 2 production writes before user confirmation.
