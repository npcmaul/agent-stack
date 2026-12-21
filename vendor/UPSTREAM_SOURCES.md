# Upstream Sources, Attribution & Optional Companion CLIs

`agent-stack` v3.1 separates verbatim vendored upstream assets from compact, attribution-credited SkillsBench-compliant domain skills (`<= 180` lines each).

## 1. Verbatim Vendored Upstream (`0` Local Edits)

| Component | Upstream Repository | License | Usage in `agent-stack` v3.1 |
|---|---|---|---|
| **Core Engineering Skills (`16` kept in manifest) + `comment-sicko.md` + `antigravity.md`** | [`backnotprop/pstack`](https://github.com/backnotprop/pstack) (mirror of Lauren Tan's `cursor/plugins/pstack`) | MIT | Vendored verbatim under `pstack/`; `core/skills/manifest.json` activates the `16` highest-ROI skills and skips `44` low-ROI/Cursor-only skills without modifying `pstack/`. |

## 2. Curated Ecosystem Inspirations (Gate 1 Popularity + Gate 2 Benchmark Verified)

| Local Curated Skill / Contract | Upstream Inspiration | Verified Adoption Signal (2026) | Why Curated Compactly |
|---|---|---|---|
| `core/contracts/DESIGN_TEMPLATE.md` | [`google-labs-code/design.md`](https://github.com/google-labs-code/design.md) & [`VoltAgent/awesome-design-md`](https://github.com/VoltAgent/awesome-design-md) | `35k-40k+` stars in 10 days | Dual-layer YAML + prose design constitution fused with `principle.md` 5 Design Genres & 6 Retention Mechanics. |
| `core/skills/swe/taste-frontend` | [`Leonxlnx/taste-skill`](https://github.com/Leonxlnx/taste-skill) (`design-taste-frontend`) | `130k+` GitHub stars | Compact `<= 100`-line Taste Dials + anti-slop ban list avoiding `7k-11k` full payload bloat. |
| `core/skills/swe/impeccable-product` | [`pbakaus/impeccable`](https://github.com/pbakaus/impeccable) | `~129k` GitHub stars | Curated OKLCH + `/critique`/`/audit` + `principle.md` state clarity, Undo, and break-testing. |
| `core/skills/swe/motion-craft` | [`emilkowalski/skills`](https://github.com/emilkowalski/skills) + [`motiondivision/motion`](https://github.com/motiondivision/motion) | `67.1k` + `37.1k` stars | Strictly post-layout physics springs, ease-outs, when NOT to animate, `prefers-reduced-motion`. |
| `core/skills/swe/browser-verify-cli` | [`vercel-labs/agent-browser`](https://github.com/vercel-labs/agent-browser) | `46k-56k` stars | `82-93%` lower token cost vs `playwright-mcp` (`~7k` vs `50k-100k+` per 10-step flow). |
| `core/skills/harness/mcp-builder` & `skill-creator` | [`anthropics/skills`](https://github.com/anthropics/skills) | `200k+` stars | Tool-reduction (`< 25` tools) & SkillsBench `1-3` compact module discipline. |
| `core/skills/harness/eval-hillclimb` | [`promptfoo/promptfoo`](https://github.com/promptfoo/promptfoo) & [`UKGovernmentBEIS/inspect_ai`](https://github.com/UKGovernmentBEIS/inspect_ai) | `~28k` stars (MIT) / UK AISI standard | Fast YAML CI regression/red-team + sandboxed Python multi-turn trajectory evals. |
| `core/skills/ds/marimo-reactive` & `ds-experiment-loop` | [`marimo-team/marimo`](https://github.com/marimo-team/marimo), [`WecoAI/aideml`](https://github.com/WecoAI/aideml), Google Research `DS-STAR` | SOTA MLE-bench & DABStep/KramaBench | Zero hidden notebook state + local `15 GiB` DuckDB/MLflow + tree-search backtracking. |
| `core/skills/l1/intent-grill` & `product-discovery` | [`mattpocock/skills`](https://github.com/mattpocock/skills), [`assimovt/productskills`](https://github.com/assimovt/productskills) | `340k+` stars (`mattpocock`) | Pre-polished zero-strawman grilling + B2B Mom Test + `principle.md` 5-Part Filter. |

## 3. Optional Companion CLI Install Commands (Per-Project / As Needed)

```bash
# SWE UI/UX & Browser Verification
npm i -g agent-browser           # Token-lean CDP browser CLI (replaces playwright-mcp)
npx @google/design.md lint DESIGN.md

# Agent Harness Evals
npm i -g promptfoo               # Fast YAML CI regression & red-teaming
uv tool install inspect-ai       # Python sandboxed trajectory evaluations

# Local-First Data Science (inside project uv venv)
uv add duckdb polars marimo mlflow pytest hypothesis ruff mypy
```
