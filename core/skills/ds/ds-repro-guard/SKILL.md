---
name: ds-repro-guard
description: "Prevent silent ML failures in Python data pipelines: split-first zero data leakage, pinned random seeds, raw dataset SHA-256 lineage, held-out classification/regression metrics, 2x bit-identical determinism check, and counterfactual test-mutation leakage verification."
---

# Data Science Reproducibility & Zero-Leakage Guard (`ds-repro-guard`)

ML code fails quietly without syntax errors. Enforce these hard invariants on every data preprocessing, feature engineering, and modeling pipeline.

## 1. Split First, Fit Strictly on Train (Zero Data Leakage)

- Perform the **seeded train / validation / test split FIRST** (for time-series, use strictly chronological forward splits - never random shuffles across time!).
- Compute ALL stateful transformations **strictly inside the train split** (or inside each CV training fold):
  - Missing-value imputation (median/mean/mode + missingness indicators).
  - Outlier clipping bounds (IQR fences / quantiles).
  - Feature scalers (`mean`/`std`, min-max), target encoders, and categorical vocabularies (handle unseen test categories safely).
- Never tune hyperparameters or select thresholds by peeking at the held-out test split; evaluate the final frozen pipeline on test ONCE.

## 2. Deterministic Lineage & Artifact Contract

- Pin explicit seeds across every RNG (`random.Random(seed)`, `numpy`, `torch`, model estimators) and lock dependencies in `uv.lock`.
- Compute the exact **SHA-256 hex digest of raw input dataset bytes** (never decoded/re-encoded lines) and log `seed`, `dataset_sha256`, `train_size`, `test_size`, `leakage_guarded: true`, fitted train preprocessing stats, and held-out metrics (`accuracy`, `precision`, `recall`, `f1`, or domain KPI) into a deterministic JSON report (`sort_keys=True`, zero volatile timestamps inside hashed reports).

## 3. Mandatory Verification Gates (Before Handoff)

1. **2x Bit-Identical Determinism:** Execute the pipeline twice consecutively and assert `sha256sum` of the output report is identical across both runs.
2. **Counterfactual Leakage Test:** Run an automated test that mutates held-out test feature values drastically (`9999999`) and asserts that every fitted train preprocessing parameter (`imputation_value`, `clip_bounds`, `means`, `stds`) stays **bit-identical**.
