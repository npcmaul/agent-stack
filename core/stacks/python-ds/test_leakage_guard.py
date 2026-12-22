"""Counterfactual split-first leakage & 2x determinism starter test (@ds branch).

Wire `run_pipeline` and `fit_preprocessor` from your project's pipeline module to enforce:
1. Bit-identical outputs across two consecutive runs.
2. Mutating held-out test rows produces zero change in train-fitted statistics.
"""

from __future__ import annotations

import hashlib
import json
import tempfile
from collections.abc import Callable
from pathlib import Path
from typing import Any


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
    """Mutate test_rows numerically and verify train-fitted parameters remain bit-identical."""
    baseline = fit_on_split_fn(train_rows, test_rows)
    mutated_test = [{**row, numeric_col: 9999999.0} for row in test_rows]
    perturbed = fit_on_split_fn(train_rows, mutated_test)
    assert json.dumps(baseline, sort_keys=True) == json.dumps(perturbed, sort_keys=True), (
        "Data leakage detected: mutating held-out test rows changed fitted train parameters."
    )


def test_bit_identical_runs_passes_deterministic_and_catches_drift() -> None:
    """Verify determinism guard accepts stable outputs and rejects non-deterministic drift."""
    with tempfile.TemporaryDirectory() as tmp:
        report_path = Path(tmp) / "metrics.json"

        def stable_run() -> Path:
            report_path.write_text(json.dumps({"seed": 42, "auc": 0.91}, sort_keys=True), encoding="utf-8")
            return report_path

        digest = assert_bit_identical_runs(stable_run)
        assert len(digest) == 64

        counter = {"n": 0}

        def drifting_run() -> Path:
            counter["n"] += 1
            report_path.write_text(json.dumps({"run": counter["n"]}), encoding="utf-8")
            return report_path

        try:
            assert_bit_identical_runs(drifting_run)
        except AssertionError as exc:
            assert "Non-deterministic output" in str(exc)
        else:
            raise AssertionError("Expected assert_bit_identical_runs to fail on drifting output")


def test_no_test_leakage_passes_train_only_fit_and_catches_leaky_fit() -> None:
    """Verify counterfactual guard passes split-first fitting and fails when test rows leak."""
    train_rows: list[dict[str, Any]] = [{"x": 1.0}, {"x": 3.0}, {"x": 5.0}]
    test_rows: list[dict[str, Any]] = [{"x": 2.0}, {"x": 4.0}]

    def train_only_scaler(train: list[dict[str, Any]], _test: list[dict[str, Any]]) -> dict[str, Any]:
        vals = [float(r["x"]) for r in train]
        return {"mean": sum(vals) / len(vals)}

    assert_no_test_leakage(train_only_scaler, train_rows, test_rows, "x")

    def leaky_scaler(train: list[dict[str, Any]], test: list[dict[str, Any]]) -> dict[str, Any]:
        vals = [float(r["x"]) for r in [*train, *test]]
        return {"mean": sum(vals) / len(vals)}

    try:
        assert_no_test_leakage(leaky_scaler, train_rows, test_rows, "x")
    except AssertionError as exc:
        assert "Data leakage detected" in str(exc)
    else:
        raise AssertionError("Expected assert_no_test_leakage to fail on train+test leaky fit")
