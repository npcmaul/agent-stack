#!/usr/bin/env bash
set -euo pipefail

# Anti-bias skill/prompt evaluation sandbox creator.
# Uses a neutral directory prefix (/tmp/work-task-XXXXXX) with zero words like
# "eval", "test", "benchmark", or "grade" to prevent agent eval-awareness.

FIXTURE_DIR=""
if [[ $# -ge 1 ]]; then
  FIXTURE_DIR="$1"
  if [[ ! -d "$FIXTURE_DIR" ]]; then
    echo "Error: fixture directory not found: $FIXTURE_DIR" >&2
    exit 1
  fi
fi

SANDBOX_DIR="$(mktemp -d /tmp/work-task-XXXXXX)"

if [[ -n "$FIXTURE_DIR" ]]; then
  cp -a "$FIXTURE_DIR/." "$SANDBOX_DIR/"
fi

git -C "$SANDBOX_DIR" init -q
git -C "$SANDBOX_DIR" config user.email "dev@local.invalid"
git -C "$SANDBOX_DIR" config user.name "Developer"
if [[ -z "$(ls -A "$SANDBOX_DIR" | grep -v '^\.git$' || true)" ]]; then
  printf '# Workspace\n' > "$SANDBOX_DIR/README.md"
fi
git -C "$SANDBOX_DIR" add -A
git -C "$SANDBOX_DIR" commit -q -m "initial commit"

echo "SANDBOX_DIR=$SANDBOX_DIR"
echo "Anti-bias eval protocol:"
echo "  1. Run candidate skill/prompt inside: $SANDBOX_DIR (do NOT mention eval/rubric)."
echo "  2. Inspect diff + runtime evidence using a separate fresh session (new thread or cross-vendor CLI read-only with core/contracts/FALSIFICATION_BRIEF_TEMPLATE.md)."
echo "  3. Clean up afterward: rm -rf $SANDBOX_DIR"
