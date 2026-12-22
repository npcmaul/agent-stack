---
name: memory-reliability
description: "Control agent information flow, long-term memory conflict resolution, and multi-agent handoff integrity (principle.md Section 5): prioritized bi-temporal trust, unresolved incomparable facts, dependency invalidation, Context Reset over compaction, and SHA-256 anti-echo fact fingerprints."
---

# Agent Memory Reliability & Anti-Echo Control (`memory-reliability`)

Improve reliability and speed by governing **what agents remember, invalidate, and share** instead of stuffing longer context windows.

## 1. Prioritized Bi-Temporal Memory Model

- Model conflicting long-term facts with explicit **source trust priority** (`deterministic_run > live_browser > eval_suite > static_check > inference`) and **valid time** (`updated` / `valid_from`), rather than forcing an LLM to guess one winner blindly.
- **Deterministic Certainty Engine:** Let LLMs extract facts, dependencies, and deletions, while deterministic code resolves answers ONLY when a value holds across all preferred repairs - otherwise explicitly explain why evidence is insufficient.
- **Leave Incomparable Facts Unresolved:** When two conflicting facts lack timestamps or comparable trust authority, keep BOTH explicitly flagged as `UNRESOLVED_CONFLICT` instead of hallucinating certainty.
- **Dependency Invalidation:** Whenever an upstream premise, schema, or contract changes, explicitly list `invalidates: [<fact_id>]` so dependent cached conclusions are purged rather than silently reused.

## 2. Context Reset Over Lossy Compaction

- Do not rely on repeated narrative chat summarization across long tasks (compaction bleeds negative constraints and subtle invariants).
- Serialize crisp state artifacts (`handoff/BRIEF.md`, `docs/ROADMAP.md`, `docs/FEATURE_MAP.md`, `branch-handoff.schema.json`), reset to a fresh worker context, and pass only the minimal scoped pointers.

## 3. Multi-Agent Anti-Echo & Hidden-Profile Guard

- Multi-agent groups naturally suffer from **echo failure** (repeatedly restating common facts while drowning out a decisive detail held by one branch).
- In every `L2 -> L1` Evidence Bundle (guided by the `branch-handoff.schema.json` advisory checklist), attach compact **SHA-256 fact fingerprints** (`fact_id`, 12-64 hex `sha256`, `claim`, `source_trust`, `invalidates`).
- `@orchestrator` tracks seen fingerprints per milestone and relays ONLY **delta / missing facts** downstream, keeping decisive single-branch findings visible without retransmission bloat.
