#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/init-workspace.sh <workspace-path> [OPTIONS]

Scaffolds a project workspace with agent-stack v3.1 Hybrid Physical 2-Layer contracts and hard hooks:
  - AGENTS.md (project contract for @orchestrator + @swe/@harness/@ds)
  - DESIGN.md (Google Stitch / awesome-design-md + 5 Genres + Taste Dials + 6 Retention Hooks)
  - handoff/BRIEF.md (5-Part Filter + Strategy/Offer + Wang 4-Step <= 55 lines)
  - handoff/FALSIFICATION_BRIEF.md (Tier 2/3 zero-rationalization audit brief template)
  - handoff/GARDENING_QUEUE.md (Pattern Buffer Queue: OPEN -> LINT_BLOCKED -> WEEDED)
  - docs/ROADMAP.md (Branch-tagged interruptible Slice Roadmap <= 60 lines)
  - docs/FEATURE_MAP.md (Materialized technical memory, DX Foundations & Gotchas)
  - .github/PULL_REQUEST_TEMPLATE.md (Optional PR template for branch pushes)
  - Optional day-1 stack starter (--stack ts-react|python-harness|python-ds|hybrid; aliases: ts, python)
  - Managed Git pre-commit and pre-push hygiene hooks (if workspace is a Git repository)

Options:
  --stack <name>  ts-react | python-harness | python-ds | hybrid (legacy aliases: ts, python)
  --init-git      Initialize a Git repository (branch: main) if missing before installing hooks.
  --dry-run       Preview planned file creations and hook install without modifying disk.
  -h, --help      Show this help message and exit.
EOF
}

TARGET_DIR=""
STACK=""
DRY_RUN=0
INIT_GIT=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --init-git)
      INIT_GIT=1
      shift
      ;;
    --stack)
      if [[ $# -lt 2 ]]; then
        echo "Error: --stack requires a value (ts-react, python-harness, python-ds, hybrid). Actionable fix: pass '--stack ts-react'." >&2
        exit 1
      fi
      STACK="$2"
      shift 2
      ;;
    -*)
      echo "Error: unknown option '$1'. Actionable fix: run 'bash scripts/init-workspace.sh --help' for valid options." >&2
      exit 1
      ;;
    *)
      if [[ -z "$TARGET_DIR" ]]; then
        TARGET_DIR="$1"
        shift
      else
        echo "Error: unexpected positional argument '$1'. Actionable fix: pass a single <workspace-path>." >&2
        exit 1
      fi
      ;;
  esac
done

if [[ -z "$TARGET_DIR" ]]; then
  echo "Error: missing <workspace-path>. Actionable fix: run 'bash scripts/init-workspace.sh <path> [--stack ts-react|python-harness|python-ds|hybrid]'." >&2
  exit 1
fi

# Map legacy aliases cleanly
case "$STACK" in
  "") ;;
  ts) STACK="ts-react" ;;
  python) STACK="python-harness" ;;
  ts-react|python-harness|python-ds|hybrid) ;;
  *)
    echo "Error: unsupported --stack '$STACK'. Actionable fix: use ts-react, python-harness, python-ds, or hybrid." >&2
    exit 1
    ;;
esac

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONTRACTS_DIR="$REPO_ROOT/core/contracts"
STACKS_DIR="$REPO_ROOT/core/stacks"
HYGIENE_SCRIPT="$REPO_ROOT/scripts/verify-hygiene.sh"

if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$TARGET_DIR/handoff" "$TARGET_DIR/docs" "$TARGET_DIR/.github"
fi

copy_if_missing() {
  local src="$1"
  local dest="$2"
  if [[ ! -f "$dest" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would create $dest"
    else
      mkdir -p "$(dirname "$dest")"
      cp "$src" "$dest"
      echo "Created $dest"
    fi
  else
    echo "Kept existing $dest"
  fi
}

copy_if_missing "$CONTRACTS_DIR/WORKSPACE_AGENTS_TEMPLATE.md" "$TARGET_DIR/AGENTS.md"
copy_if_missing "$CONTRACTS_DIR/DESIGN_TEMPLATE.md" "$TARGET_DIR/DESIGN.md"
copy_if_missing "$CONTRACTS_DIR/BRIEF_TEMPLATE.md" "$TARGET_DIR/handoff/BRIEF.md"
copy_if_missing "$CONTRACTS_DIR/FALSIFICATION_BRIEF_TEMPLATE.md" "$TARGET_DIR/handoff/FALSIFICATION_BRIEF.md"
copy_if_missing "$CONTRACTS_DIR/GARDENING_QUEUE_TEMPLATE.md" "$TARGET_DIR/handoff/GARDENING_QUEUE.md"
copy_if_missing "$CONTRACTS_DIR/ROADMAP_TEMPLATE.md" "$TARGET_DIR/docs/ROADMAP.md"
copy_if_missing "$CONTRACTS_DIR/FEATURE_MAP_TEMPLATE.md" "$TARGET_DIR/docs/FEATURE_MAP.md"
copy_if_missing "$CONTRACTS_DIR/PULL_REQUEST_TEMPLATE.md" "$TARGET_DIR/.github/PULL_REQUEST_TEMPLATE.md"

case "$STACK" in
  ts-react)
    copy_if_missing "$STACKS_DIR/ts-react/eslint.boundaries.mjs" "$TARGET_DIR/eslint.boundaries.mjs"
    ;;
  python-harness)
    copy_if_missing "$STACKS_DIR/python-harness/pyproject.toml" "$TARGET_DIR/pyproject.toml"
    copy_if_missing "$STACKS_DIR/python-harness/promptfoo.yaml" "$TARGET_DIR/evals/promptfoo.yaml"
    ;;
  python-ds)
    copy_if_missing "$STACKS_DIR/python-ds/pyproject.toml" "$TARGET_DIR/pyproject.toml"
    copy_if_missing "$STACKS_DIR/python-ds/test_leakage_guard.py" "$TARGET_DIR/tests/test_leakage_guard.py"
    ;;
  hybrid)
    copy_if_missing "$STACKS_DIR/ts-react/eslint.boundaries.mjs" "$TARGET_DIR/eslint.boundaries.mjs"
    copy_if_missing "$STACKS_DIR/python-harness/pyproject.toml" "$TARGET_DIR/pyproject.toml"
    copy_if_missing "$STACKS_DIR/python-harness/promptfoo.yaml" "$TARGET_DIR/evals/promptfoo.yaml"
    copy_if_missing "$STACKS_DIR/python-ds/test_leakage_guard.py" "$TARGET_DIR/tests/test_leakage_guard.py"
    ;;
esac

if [[ "$INIT_GIT" -eq 1 ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would initialize Git repo (main) if absent -> $TARGET_DIR"
  elif ! git -C "$TARGET_DIR" rev-parse --git-dir >/dev/null 2>&1; then
    mkdir -p "$TARGET_DIR"
    git -C "$TARGET_DIR" init -q -b main
    echo "Initialized Git repository (main) -> $TARGET_DIR"
  fi
fi

# Install deterministic Git pre-commit and pre-push hygiene hooks if target is a Git repository
if [[ -d "$TARGET_DIR" ]] && git -C "$TARGET_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  CUSTOM_HOOKS_PATH="$(git -C "$TARGET_DIR" config --get core.hooksPath 2>/dev/null || true)"
  if [[ -n "$CUSTOM_HOOKS_PATH" ]]; then
    if [[ "$CUSTOM_HOOKS_PATH" == /* ]]; then
      GIT_HOOKS_DIR="$CUSTOM_HOOKS_PATH"
    else
      GIT_TOP_DIR="$(git -C "$TARGET_DIR" rev-parse --show-toplevel)"
      GIT_HOOKS_DIR="$GIT_TOP_DIR/$CUSTOM_HOOKS_PATH"
    fi
    echo "Using active Git core.hooksPath -> $GIT_HOOKS_DIR"
  else
    GIT_ABS_DIR="$(git -C "$TARGET_DIR" rev-parse --path-format=absolute --git-common-dir)"
    GIT_HOOKS_DIR="$GIT_ABS_DIR/hooks"
  fi
  PRE_COMMIT="$GIT_HOOKS_DIR/pre-commit"
  PRE_PUSH="$GIT_HOOKS_DIR/pre-push"
  if [[ ! -f "$PRE_COMMIT" ]] || grep -q "agent-stack-managed-hygiene-hook" "$PRE_COMMIT"; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would install Git pre-commit hygiene hook -> $PRE_COMMIT"
    else
      mkdir -p "$GIT_HOOKS_DIR"
      cat > "$PRE_COMMIT" <<EOF
#!/usr/bin/env bash
# agent-stack-managed-hygiene-hook
set -euo pipefail
exec bash "$HYGIENE_SCRIPT" --staged-only "\$(git rev-parse --show-toplevel)"
EOF
      chmod +x "$PRE_COMMIT"
      echo "Installed Git pre-commit hygiene hook -> $PRE_COMMIT"
    fi
  else
    echo "Kept existing custom Git pre-commit hook -> $PRE_COMMIT"
  fi
  if [[ ! -f "$PRE_PUSH" ]] || grep -q "agent-stack-managed-pre-push-hook" "$PRE_PUSH"; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "[dry-run] Would install Git pre-push hygiene hook -> $PRE_PUSH"
    else
      mkdir -p "$GIT_HOOKS_DIR"
      {
        printf '#!/usr/bin/env bash\n'
        printf '# agent-stack-managed-pre-push-hook\n'
        printf 'set -euo pipefail\n'
        printf 'HYGIENE_SCRIPT=%q\n' "$HYGIENE_SCRIPT"
        cat <<'EOF'
REMOTE_NAME="${1:-}"
if [[ "$REMOTE_NAME" != "origin" ]]; then
  echo "[HYGIENE pre-push BLOCK] Pushing to non-origin remote '$REMOTE_NAME' is forbidden. Actionable fix: push feature branches only to 'origin'." >&2
  exit 2
fi

REPO_TOP="$(git rev-parse --show-toplevel)"
ZERO_SHA="0000000000000000000000000000000000000000"
PUSHED_SHAS=()

while read -r _local_ref local_sha remote_ref _remote_sha; do
  [[ -z "${remote_ref:-}" ]] && continue
  case "$remote_ref" in
    refs/heads/main|refs/heads/master)
      echo "[HYGIENE pre-push BLOCK] Direct push to protected branch '$remote_ref' is forbidden. Actionable fix: push a feature branch (feat/<slice> or fix/<slug>) and open a PR." >&2
      exit 2
      ;;
  esac
  if [[ "$local_sha" != "$ZERO_SHA" ]]; then
    PUSHED_SHAS+=("$local_sha")
  fi
done

if [[ "${#PUSHED_SHAS[@]}" -eq 0 ]]; then
  exit 0
fi

BASE_REF=""
for candidate in origin/main origin/master main master; do
  if git -C "$REPO_TOP" rev-parse --verify "${candidate}^{commit}" >/dev/null 2>&1; then
    BASE_REF="$candidate"
    break
  fi
done

if [[ -n "$BASE_REF" ]]; then
  for sha in "${PUSHED_SHAS[@]}"; do
    bash "$HYGIENE_SCRIPT" --base "$BASE_REF" --head "$sha" "$REPO_TOP"
  done
else
  for sha in "${PUSHED_SHAS[@]}"; do
    bash "$HYGIENE_SCRIPT" --head "$sha" "$REPO_TOP"
  done
fi
EOF
      } > "$PRE_PUSH"
      chmod +x "$PRE_PUSH"
      echo "Installed Git pre-push hygiene hook -> $PRE_PUSH"
    fi
  else
    echo "Kept existing custom Git pre-push hook -> $PRE_PUSH"
  fi
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] Workspace preview complete: $TARGET_DIR${STACK:+ (stack: $STACK)}"
else
  echo "Workspace ready: $TARGET_DIR${STACK:+ (stack: $STACK)}"
fi
