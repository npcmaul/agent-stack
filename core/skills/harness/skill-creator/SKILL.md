---
name: skill-creator
description: "Author, audit, and A/B benchmark portable agentskills.io SKILL.md modules inspired by anthropics/skills skill-creator and SkillsBench findings: <=180-line compactness, 1-3 focused modules per task, human-curated over self-generated, and neutral eval-sandbox verification."
disable-model-invocation: true
---

# Portable Skill Authoring & Empirical Verification (`skill-creator`)

Curated from `anthropics/skills` (`skill-creator`) and SkillsBench (2026) empirical findings.
Invoke ONLY when creating, pruning, or refactoring a `SKILL.md` module.

## 1. SkillsBench Empirical Laws (Mandatory Constraints)

1. **Compact Procedural Guidance Wins:** Focused `1-3` module skills raise pass rates `+16 pp` to `+25 pp` and reduce total tokens by cutting trial-and-error loops. Exhaustive prose manuals **hurt pass rates (`-2.9 pp`)**.
2. **Hard Size Ceiling:** Keep every authored `SKILL.md` strictly **`<= 180` lines** (CI fails at `> 250` lines) with zero filler prose, zero duplicate advice across sibling skills, and zero personal `/home/<user>` paths.
3. **Human-Curated Beats Self-Generated:** Never let an agent silently auto-save unreviewed skills into active profiles (SkillsBench showed self-generated skills yield `~0` or negative lift). Propose edits via transcript mining (`mine-transcripts.py` / `state.db`) and promote ONLY after review + A/B proof.

## 2. Portable `agentskills.io` Contract (`agy` + Hermes Compatible)

- Directory layout: `core/skills/<group>/<slug>/SKILL.md` (optional concise `references/` loaded on-demand).
- YAML frontmatter MUST define only portable keys: `name`, `description` (1-2 clear trigger sentences), and optional `disable-model-invocation: true` for rare/phase-gated skills (`0` Turn-1 passive tax).
- Use plain dashes (`-`, never em dashes) and deterministic verifiable rules ("run X and assert Y") instead of vague aspirations ("write good code").

## 3. Mandatory Neutral A/B Promotion Gate

Before adding a new skill to `core/skills/manifest.json`:
1. Spawn two isolated neutral sandboxes via `scripts/eval-sandbox.sh` (`/tmp/work-task-*`).
2. Run a lighter worker tier (`flash`) on identical realistic briefs: **Control (without skill)** vs. **Treatment (with skill)**.
3. Require measurable behavioral pass-rate lift (or token/turn reduction at equal `100%` pass) with zero regressions and `verify-hygiene.sh PASS`.
