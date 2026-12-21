---
name: eval-hillclimb
description: "Evaluation-driven agent hill-climbing using Promptfoo YAML CI suites and Inspect AI sandboxed trajectories: golden datasets first, multi-run variance scoring, trajectory efficiency, recovery latency, and anti-eval-awareness neutral fixtures."
---

# Eval-Driven Hill-Climbing (`eval-hillclimb`)

Turn non-deterministic agent behavior into repeatable engineering evidence before tuning prompts or changing models (`Audit -> Evals -> Deploy`).

## 1. Golden Dataset First (Before Prompt Tuning)

- Never tune prompts on vibes or single-shot chats.
- Construct a versioned `evals/golden_cases.json` (or `promptfoo.yaml`) containing:
  - Representative happy paths from real captured workflows.
  - Messy real-world unhappy paths (malformed inputs, missing fields, conflicting facts, tool errors).
  - Adversarial red-team / prompt-injection cases.
- Score every candidate change across **multiple runs** (`n >= 3` for non-deterministic paths) to measure **output distribution and variance**, not lucky single-run wins.

## 2. Two-Tier Eval Stack (Zero SaaS Lock-In)

1. **Fast CI Regression & Red-Teaming (`Promptfoo`):**
   - Declarative YAML config (`promptfoo.yaml`) checking JSON schema validity, tool-call arguments, deterministic bypass rates, and injection defense on every commit/PR.
2. **Deep Sandboxed Multi-Turn Trajectory Evals (`Inspect AI`):**
   - Python-native isolated evaluation suites measuring end-to-end multi-step recovery inside containers/sandboxes when changing agent loops, memory architectures, or toolsets.

## 3. Three Core Harness Metrics

Track all three on every hill-climb iteration:
1. **Task Pass Rate & Variance:** Literal behavioral pass rate across golden + adversarial fixtures (zero diluted assertions).
2. **Trajectory Efficiency:** Turns, tool calls, and total tokens per successful completion (catch looping and unnecessary spawns).
3. **Recovery Latency:** Whether failing tool outputs trigger targeted self-correction within `MAX_RETRIES=3` or derail the run.

## 4. Anti-Eval-Awareness Discipline

When benchmarking skills or agent prompts, ALWAYS execute inside neutrally named sandboxes (`scripts/eval-sandbox.sh` -> `/tmp/work-task-*`) free of `eval`, `test`, `grade`, or `bench` hints so agents cannot game evaluation cues.
