#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: bash scripts/init-workspace.sh <workspace-path>" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="$1"
HYGIENE_SCRIPT="$REPO_ROOT/scripts/verify-hygiene.sh"

mkdir -p "$TARGET_DIR/handoff" "$TARGET_DIR/docs"

copy_if_missing() {
  local src="$1"
  local dest="$2"
  if [[ ! -f "$dest" ]]; then
    cp "$src" "$dest"
    echo "Created $dest"
  else
    echo "Kept existing $dest"
  fi
}

copy_if_missing "$REPO_ROOT/openbot/WORKSPACE_AGENTS_TEMPLATE.md" "$TARGET_DIR/AGENTS.md"
copy_if_missing "$REPO_ROOT/openbot/BRIEF_TEMPLATE.md" "$TARGET_DIR/handoff/BRIEF.md"
copy_if_missing "$REPO_ROOT/openbot/GARDENING_QUEUE_TEMPLATE.md" "$TARGET_DIR/handoff/GARDENING_QUEUE.md"
copy_if_missing "$REPO_ROOT/openbot/FEATURE_MAP_TEMPLATE.md" "$TARGET_DIR/docs/FEATURE_MAP.md"

# Install deterministic Git pre-commit hygiene hook if target is a Git repository
if git -C "$TARGET_DIR" rev-parse --git-dir >/dev/null 2>&1; then
  GIT_ABS_DIR="$(git -C "$TARGET_DIR" rev-parse --path-format=absolute --git-dir)"
  GIT_HOOKS_DIR="$GIT_ABS_DIR/hooks"
  mkdir -p "$GIT_HOOKS_DIR"
  PRE_COMMIT="$GIT_HOOKS_DIR/pre-commit"
  if [[ ! -f "$PRE_COMMIT" ]] || grep -q "agent-stack-managed-hygiene-hook" "$PRE_COMMIT"; then
    cat > "$PRE_COMMIT" <<EOF
#!/usr/bin/env bash
# agent-stack-managed-hygiene-hook
set -euo pipefail
exec bash "$HYGIENE_SCRIPT" "\$(git rev-parse --show-toplevel)"
EOF
    chmod +x "$PRE_COMMIT"
    echo "Installed Git pre-commit hygiene hook -> $PRE_COMMIT"
  else
    echo "Kept existing custom Git pre-commit hook -> $PRE_COMMIT"
  fi
fi

echo "Workspace ready: $TARGET_DIR"
