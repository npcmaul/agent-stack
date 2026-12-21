---
name: ds-experiment-loop
description: "Structured DS/ML experimentation combining Google Research DS-STAR (heterogeneous file analyzer + iterative verifier) and AIDE (tree-search hypothesis exploration with backtracking) backed by local MLflow tracking inside a 15 GiB RAM workstation."
---

# DS-STAR + AIDE Local Experimentation Loop (`ds-experiment-loop`)

Run disciplined, local-first ML/data experiments without wasting RAM or drifting into undocumented notebook chaos.

## 1. Stage 1 - Heterogeneous Data Audit (DS-STAR Analyzer)

Before writing modeling code, profile every raw data asset (CSV, Parquet, JSON, Excel, unstructured text/PDF):
- Use **DuckDB** or **Polars** for out-of-core / in-process multi-GB profiling inside `15 GiB` RAM (check `resource-guard.sh` before loading large tables).
- Record exact row counts, schema types, missingness rates, extreme outliers (`min/median/p95/max`), target class balance, time columns, and raw file `dataset_sha256`.
- Flag data-quality traps (duplicate IDs, target leakage columns, post-outcome features, skewed units) explicitly before modeling.

## 2. Stage 2 - Leakage-Free Baseline First

- Build the simplest possible leakage-free end-to-end baseline (following `ds-repro-guard`) and log run #0 (`baseline`) to local **MLflow** (`mlruns/`).
- Establish the real evaluation metric aligned to business value (e.g., PR-AUC / F1 / cost-weighted recall for imbalanced churn/fraud, not misleading raw accuracy).

## 3. Stage 3 - Tree-Search Iteration With Backtracking (AIDE Pattern)

- Treat experiments as a **search tree of isolated hypotheses**, not one mutated spaghetti script:
  - Branch 1-2 clean hypotheses per round (feature engineering, outlier/imputation handling, model family, regularization), keeping each change atomic and attributable.
  - Score strictly on train-only K-fold / chronological CV; **backtrack immediately** to the best prior node whenever a branch fails to beat the baseline or adds unjustified complexity.
  - Log every run's `git_sha`, `dataset_sha256`, `seed`, parameters, CV metrics, and held-out test metrics in local MLflow (plus `benchmark-checklist` vetting for confounders/variance).
- Respect `resource-guard.sh`: run at most `2` parallel lightweight training sweeps when RAM `< 80%`, `1` at `80-89%`, and cap worker threads cleanly.
