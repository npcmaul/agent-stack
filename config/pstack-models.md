# pstack model configuration for Antigravity (agy).
# Per pstack/docs/harness/antigravity.md, invoke_subagent accepts only tiers:
# inherit, inherit-parent, auto, pro, flash, flash_lite.
# Never write Cursor slugs or raw `agy models` slugs here; raw slugs live in openbot/bots.json.
# defaults: 3
# budget: 15 GiB RAM solo workstation (prefer inherit-parent + flash for sweeps)
feature, refactoring: inherit-parent
bug-fix: inherit-parent
perf-issue: pro
hillclimb: pro
judgment and prose: pro
hardest tasks: pro
how explorer: flash
how explainer: inherit-parent
why investigators: flash
why synthesizer: inherit-parent
reflect tooling: flash
reflect judgment, divergent, synthesizer: pro
arena runners: pro, inherit-parent
arena cross-judge pool: pro, inherit-parent
swarm workers: inherit-parent
architect runners: pro, inherit-parent
interrogate reviewers: pro, inherit-parent
