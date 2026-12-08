#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PSTACK_DIR="$REPO_ROOT/pstack"
PSTACK_SKILLS_DIR="$PSTACK_DIR/skills"
CUSTOM_SKILLS_DIR="$REPO_ROOT/custom-skills"
COMMENT_SICKO_SRC="$PSTACK_DIR/agents/comment-sicko.md"
GLOBAL_AGENTS_SRC="$REPO_ROOT/config/GLOBAL_AGENTS.md"
MODELS_SRC="$REPO_ROOT/config/pstack-models.md"

HOST_HOME="${AGENT_STACK_HOME:-$HOME}"
OPENBOT_HOME="${OPENBOT_SANDBOX_HOME:-$HOST_HOME/Work/openbot-sandbox/home}"

OVERLAPPING_LEGACY_SKILLS=(
  "handoff"
  "systematic-debugging"
  "test-driven-development"
  "verification-before-completion"
)

OMARCHY_SKILLS=(
  "omarchy"
  "omarchy-contribute"
  "omarchy-diagnose-crash"
  "omarchy-make-app"
  "omarchy-make-game"
  "omarchy-make-plugin"
  "omarchy-make-theme"
)

sync_skills() {
  local dest="$1"
  mkdir -p "$dest"

  # Remove stale broken symlinks that previously pointed into agent-stack
  for existing in "$dest"/*; do
    [[ -L "$existing" ]] || continue
    local target
    target="$(readlink "$existing" || true)"
    if [[ ( "$target" == *"/agent-stack/pstack/skills/"* || "$target" == *"/agent-stack/custom-skills/"* ) && ! -d "$existing" ]]; then
      rm -f "$existing"
    fi
  done

  local count=0
  for skill_path in "$PSTACK_SKILLS_DIR"/*; do
    [[ -d "$skill_path" ]] || continue
    local skill_name
    skill_name="$(basename "$skill_path")"
    ln -sfn "$skill_path" "$dest/$skill_name"
    count=$((count + 1))
  done

  local custom_count=0
  if [[ -d "$CUSTOM_SKILLS_DIR" ]]; then
    for skill_path in "$CUSTOM_SKILLS_DIR"/*; do
      [[ -d "$skill_path" && -f "$skill_path/SKILL.md" ]] || continue
      local skill_name
      skill_name="$(basename "$skill_path")"
      if [[ -d "$PSTACK_SKILLS_DIR/$skill_name" ]]; then
        echo "Error: custom skill '$skill_name' collides with upstream pstack skill" >&2
        exit 1
      fi
      ln -sfn "$skill_path" "$dest/$skill_name"
      custom_count=$((custom_count + 1))
    done
  fi

  echo "Linked $count pstack + $custom_count custom skills -> $dest"
}

sync_environment() {
  local base_home="$1"
  local label="$2"
  local skills_dir="$base_home/.agents/skills"
  local gemini_dir="$base_home/.gemini"
  local gemini_cfg_dir="$gemini_dir/config"
  local gemini_agents_dir="$gemini_cfg_dir/agents"

  mkdir -p "$skills_dir" "$gemini_cfg_dir" "$gemini_agents_dir" "$base_home/.pstack"

  # Layer 1: Single-track global AGENTS.md (replaces any legacy Nix symlink)
  rm -f "$gemini_dir/AGENTS.md"
  ln -sfn "$GLOBAL_AGENTS_SRC" "$gemini_dir/AGENTS.md"

  # Layer 2a: Clean non-Nix skills.json pointing to this home's .agents/skills
  rm -f "$gemini_cfg_dir/skills.json"
  printf '{"entries":[{"path":"%s"}]}\n' "$skills_dir" > "$gemini_cfg_dir/skills.json"

  # Layer 2b: Global comment-sicko subagent for /no-comments
  ln -sfn "$COMMENT_SICKO_SRC" "$gemini_agents_dir/comment-sicko.md"

  # Layer 2c: Antigravity tier model config (canonical + legacy compat link)
  cp "$MODELS_SRC" "$base_home/.agents/pstack-models.md"
  ln -sfn "$base_home/.agents/pstack-models.md" "$base_home/.pstack/models.md"

  # Layer 2d: All 60 backnotprop/pstack skills + custom-skills
  sync_skills "$skills_dir"

  echo "Synced $label environment -> $base_home"
}

cleanup_host_overlaps() {
  local host_skills="$HOST_HOME/.agents/skills"
  local removed=0

  for s in "${OVERLAPPING_LEGACY_SKILLS[@]}"; do
    if [[ -L "$host_skills/$s" ]]; then
      rm -f "$host_skills/$s"
      removed=$((removed + 1))
    fi
  done

  # Omarchy skills already live in ~/.gemini/config/skills/; remove duplicate symlinks from ~/.agents/skills/
  if [[ -d "$HOST_HOME/.gemini/config/skills" ]]; then
    for s in "${OMARCHY_SKILLS[@]}"; do
      if [[ -L "$host_skills/$s" && -e "$HOST_HOME/.gemini/config/skills/$s" ]]; then
        rm -f "$host_skills/$s"
        removed=$((removed + 1))
      fi
    done
  fi

  echo "Cleaned $removed overlapping/duplicate symlinks in $host_skills (grilling preserved)"
}

sync_environment "$HOST_HOME" "host"
cleanup_host_overlaps

if [[ -d "$OPENBOT_HOME" ]]; then
  sync_environment "$OPENBOT_HOME" "openbot-sandbox"

  OPENBOT_AGENTS_DIR="$OPENBOT_HOME/OpenBot/Agents"
  if [[ -d "$OPENBOT_AGENTS_DIR" ]]; then
    for agent_dir in "$OPENBOT_AGENTS_DIR"/agent-*; do
      [[ -d "$agent_dir" ]] || continue
      sync_skills "$agent_dir/.agents/skills"
    done
  fi
fi

echo "Done. Verifying core links:"
ls -l "$HOST_HOME/.gemini/AGENTS.md" "$HOST_HOME/.gemini/config/agents/comment-sicko.md" "$HOST_HOME/.agents/skills/poteto-mode"
