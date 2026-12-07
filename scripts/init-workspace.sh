#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: bash scripts/init-workspace.sh <workspace-path>" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_DIR="$1"

mkdir -p "$TARGET_DIR/handoff"

if [[ ! -f "$TARGET_DIR/AGENTS.md" ]]; then
  cp "$REPO_ROOT/openbot/WORKSPACE_AGENTS_TEMPLATE.md" "$TARGET_DIR/AGENTS.md"
  echo "Created $TARGET_DIR/AGENTS.md"
else
  echo "Kept existing $TARGET_DIR/AGENTS.md"
fi

if [[ ! -f "$TARGET_DIR/handoff/BRIEF.md" ]]; then
  cp "$REPO_ROOT/openbot/BRIEF_TEMPLATE.md" "$TARGET_DIR/handoff/BRIEF.md"
  echo "Created $TARGET_DIR/handoff/BRIEF.md"
else
  echo "Kept existing $TARGET_DIR/handoff/BRIEF.md"
fi

echo "Workspace ready: $TARGET_DIR"
