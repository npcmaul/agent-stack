---
name: marimo-reactive
description: "Reactive, Git-friendly Python notebook and local analytics workflow inspired by marimo-team/skills: deterministic top-to-bottom DAG execution (zero hidden Jupyter state), DuckDB/Polars local EDA, and clean refactoring into uv-locked modular .py packages."
---

# Reactive Notebooks & Local Analytics (`marimo-reactive`)

Prefer **marimo** over legacy `.ipynb` Jupyter notebooks for exploratory data science so AI agents never suffer hidden out-of-order cell state or unreadable JSON diffs.

## 1. Reactive DAG Hygiene (Zero Hidden State)

- Every `marimo` notebook is a pure `.py` file whose cells execute deterministically according to variable dependency order.
- Enforce clean cell boundaries:
  - Keep pure imports, constants, and raw data loading (`DuckDB` / `Polars`) in dedicated top cells.
  - Avoid mutating global variables across cells; return explicit outputs from each cell so re-running any upstream parameter updates all downstream metrics/charts deterministically.
  - Use `marimo check <notebook.py>` (and `python3 <notebook.py>` script execution mode) to verify zero circular dependencies, unused variables, or broken cells.

## 2. Local `15 GiB` RAM Analytics Stack

- **DuckDB:** Query Parquet/CSV/JSON directly from disk with SQL aggregations before pulling bounded summaries into Python memory.
- **Polars:** Prefer lazy frames (`pl.scan_parquet` / `pl.scan_csv` -> `.collect()`) over eager Pandas copies on large datasets.
- **Environment Lock:** Manage every project inside an isolated `uv` virtual environment (`pyproject.toml` + `uv.lock`); never run global `pip install`.

## 3. Mandatory Notebook-to-Module Graduation

Notebooks are for exploration, visual storytelling, and stakeholder demos - **never production pipelines**:
- Once an approach wins CV validation in `marimo`, refactor data ingestion, train-only preprocessing, model training, and evaluation into pure, unit-tested `.py` modules under `src/` or `pipelines/`.
- Have the `marimo` notebook import and render the verified module artifacts (`artifacts/model_report.json`) rather than duplicating logic.
- *(Project-scoped extensions: load `dbt-agent-skills` only when `dbt_project.yml` exists, or `huggingface/skills` only when benchmarking open weights.)*
