#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PSTACK_SKILLS_DIR="$REPO_ROOT/pstack/skills"
TARGET_SKILLS_DIR="${AGENT_SKILLS_DIR:-$HOME/.agents/skills}"
OPENBOT_HOME="${OPENBOT_SANDBOX_HOME:-$HOME/Work/openbot-sandbox/home}"
OPENBOT_SKILLS_DIR="$OPENBOT_HOME/.agents/skills"
PSTACK_CONFIG_DIR="${PSTACK_CONFIG_DIR:-$HOME/.pstack}"
OPENBOT_PSTACK_DIR="$OPENBOT_HOME/.pstack"

sync_skills() {
  local dest="$1"
  mkdir -p "$dest"
  local count=0
  for skill_path in "$PSTACK_SKILLS_DIR"/*; do
    [[ -d "$skill_path" ]] || continue
    local skill_name
    skill_name="$(basename "$skill_path")"
    ln -sfn "$skill_path" "$dest/$skill_name"
    count=$((count + 1))
  done
  echo "Linked $count pstack skills -> $dest"
}

sync_models() {
  local dest="$1"
  mkdir -p "$dest"
  cp "$REPO_ROOT/config/pstack-models.md" "$dest/models.md"
  echo "Installed model config -> $dest/models.md"
}

sync_skills "$TARGET_SKILLS_DIR"
sync_models "$PSTACK_CONFIG_DIR"

if [[ -d "$OPENBOT_HOME" ]]; then
  sync_skills "$OPENBOT_SKILLS_DIR"
  sync_models "$OPENBOT_PSTACK_DIR"

  OPENBOT_AGENTS_DIR="$OPENBOT_HOME/OpenBot/Agents"
  if [[ -d "$OPENBOT_AGENTS_DIR" ]]; then
    for agent_dir in "$OPENBOT_AGENTS_DIR"/agent-*; do
      [[ -d "$agent_dir" ]] || continue
      sync_skills "$agent_dir/.agents/skills"
    done
  fi
fi

echo "Done. Verifying poteto-mode link:"
ls -l "$TARGET_SKILLS_DIR/poteto-mode"
