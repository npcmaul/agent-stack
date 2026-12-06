---
description: pstack per-role model choices (overrides skill defaults)
alwaysApply: true
---
# pstack model configuration. One line per role. Delete a line to fall back to the skill default.
# All slugs below are verified from `agy models` (100% agy, multi-family Gemini 4 + Claude 5.5, zero external billing).
# Panel lists are sized for 15 GiB RAM discipline while preserving cross-family review diversity.
feature, refactoring: claude-sonnet-5-5-high
bug-fix: claude-sonnet-5-5-high
perf-issue: gemini-4-neon-high
hillclimb: gemini-4-neon-high
judgment and prose: claude-opus-5-5-high
hardest tasks: claude-opus-5-5-high
how explorer: gemini-4-hydrogen-medium
how explainer: claude-opus-5-5-medium
why investigators: gemini-4-hydrogen-medium
why synthesizer: claude-opus-5-5-medium
reflect tooling: gemini-4-neon-high
reflect judgment, divergent, synthesizer: claude-opus-5-5-high
arena runners: claude-opus-5-5-high, gemini-4-neon-xhigh
arena cross-judge pool: claude-opus-5-5-high, gemini-4-neon-xhigh, claude-sonnet-5-5-high
swarm workers: claude-sonnet-5-5-high
architect runners: claude-opus-5-5-high, gemini-4-neon-xhigh
interrogate reviewers: claude-opus-5-5-high, gemini-4-neon-xhigh, claude-sonnet-5-5-high
