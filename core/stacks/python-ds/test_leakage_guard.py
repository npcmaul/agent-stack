"""Counterfactual split-first leakage & 2x determinism starter test (@ds branch).

Wire `run_pipeline` and `fit_preprocessor` from your project's pipeline module to enforce:
1. Bit-identical outputs across two consecutive runs.
2. Mutating held-out test rows produces zero change in train-fitted statistics.
"""

from __future__ import annotations

import hashlib
import json
from pathlib import Path
from typing import Any, Callable


def assert_bit_identical_runs(run_fn: Callable[[], Path]) -> str:
    """Execute a deterministic pipeline twice and verify identical report SHA-256."""
    path_one = run_fn()
    hash_one = hashlib.sha256(path_one.read_bytes()).hexdigest()
    path_two = run_fn()
    hash_two = hashlib.sha256(path_two.read_bytes()).hexdigest()
    assert hash_one == hash_two, f"Non-deterministic output: {hash_one} != {hash_two}"
    return hash_one


def assert_no_test_leakage(
    fit_on_split_fn: Callable[[list[dict[str, Any]], list[dict[str, Any]]], dict[str, Any]],
    train_rows: list[dict[str, Any]],
    test_rows: list[dict[str, Any]],
    numeric_col: str,
) -> None:
    """Mutate test_rows drastically and verify train-fitted parameters remain bit-identical."""
    baseline = fit_on_split_fn(train_rows, test_rows)
    mutated_test = [{**row, numeric_col: "9999999.0"} for row in test_rows]
    perturbed = fit_on_split_fn(train_rows, mutated_test)
    assert json.dumps(baseline, sort_keys=True) == json.dumps(perturbed, sort_keys=True), (
        "Data leakage detected: mutating held-out test rows changed fitted train parameters."
    )
