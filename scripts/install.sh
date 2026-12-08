#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/install.sh [OPTIONS]

Synchronizes single-track agent-stack assets symmetrically across Host and OpenBot Sandbox:
  - config/GLOBAL_AGENTS.md -> ~/.gemini/AGENTS.md (+ sandbox)
  - clean skills.json -> ~/.gemini/config/skills.json (+ sandbox)
  - pstack/agents/comment-sicko.md -> ~/.gemini/config/agents/comment-sicko.md (+ sandbox)
  - config/pstack-models.md -> ~/.agents/pstack-models.md + ~/.pstack/models.md (+ sandbox)
  - 60 pstack skills + custom-skills/ -> ~/.agents/skills/ (+ sandbox + OpenBot/Agents/agent-*)
  - cleans overlapping legacy Nix skill symlinks and duplicate omarchy* symlinks (preserves grilling)

Options:
  --dry-run   Preview all planned actions without modifying any files or symlinks.
  -h, --help  Show this help message and exit.

Environment overrides:
  AGENT_STACK_HOME      Override host home directory (default: $HOME)
  OPENBOT_SANDBOX_HOME  Override OpenBot sandbox home (default: $AGENT_STACK_HOME/Work/openbot-sandbox/home)
EOF
}

DRY_RUN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option '$1'. Actionable fix: run 'bash scripts/install.sh --help' for valid options." >&2
      exit 1
      ;;
  esac
done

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

run_op() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    return 0
  fi
  "$@"
}

sync_skills() {
  local dest="$1"
  run_op mkdir -p "$dest"

  if [[ -d "$dest" ]]; then
    for existing in "$dest"/*; do
      [[ -L "$existing" ]] || continue
      local target
      target="$(readlink "$existing" || true)"
      if [[ ( "$target" == *"/agent-stack/pstack/skills/"* || "$target" == *"/agent-stack/custom-skills/"* ) && ! -d "$existing" ]]; then
        run_op rm -f "$existing"
      fi
    done
  fi

  local count=0
  for skill_path in "$PSTACK_SKILLS_DIR"/*; do
    [[ -d "$skill_path" ]] || continue
    local skill_name
    skill_name="$(basename "$skill_path")"
    run_op ln -sfn "$skill_path" "$dest/$skill_name"
    count=$((count + 1))
  done

  local custom_count=0
  if [[ -d "$CUSTOM_SKILLS_DIR" ]]; then
    for skill_path in "$CUSTOM_SKILLS_DIR"/*; do
      [[ -d "$skill_path" && -f "$skill_path/SKILL.md" ]] || continue
      local skill_name
      skill_name="$(basename "$skill_path")"
      if [[ -d "$PSTACK_SKILLS_DIR/$skill_name" ]]; then
        echo "Error: custom skill '$skill_name' collides with upstream pstack skill. Actionable fix: rename custom-skills/$skill_name to a unique slug." >&2
        exit 1
      fi
      run_op ln -sfn "$skill_path" "$dest/$skill_name"
      custom_count=$((custom_count + 1))
    done
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would link $count pstack + $custom_count custom skills -> $dest"
  else
    echo "Linked $count pstack + $custom_count custom skills -> $dest"
  fi
}

sync_environment() {
  local base_home="$1"
  local label="$2"
  local skills_dir="$base_home/.agents/skills"
  local gemini_dir="$base_home/.gemini"
  local gemini_cfg_dir="$gemini_dir/config"
  local gemini_agents_dir="$gemini_cfg_dir/agents"

  run_op mkdir -p "$skills_dir" "$gemini_cfg_dir" "$gemini_agents_dir" "$base_home/.pstack"

  # Layer 1: Single-track global AGENTS.md (replaces any legacy Nix symlink)
  run_op rm -f "$gemini_dir/AGENTS.md"
  run_op ln -sfn "$GLOBAL_AGENTS_SRC" "$gemini_dir/AGENTS.md"

  # Layer 2a: Clean non-Nix skills.json pointing to this home's .agents/skills
  if [[ "$DRY_RUN" -eq 0 ]]; then
    rm -f "$gemini_cfg_dir/skills.json"
    printf '{"entries":[{"path":"%s"}]}\n' "$skills_dir" > "$gemini_cfg_dir/skills.json"
  fi

  # Layer 2b: Global comment-sicko subagent for /no-comments
  run_op ln -sfn "$COMMENT_SICKO_SRC" "$gemini_agents_dir/comment-sicko.md"

  # Layer 2c: Antigravity tier model config (canonical + legacy compat link)
  run_op cp "$MODELS_SRC" "$base_home/.agents/pstack-models.md"
  run_op ln -sfn "$base_home/.agents/pstack-models.md" "$base_home/.pstack/models.md"

  # Layer 2d: All 60 backnotprop/pstack skills + custom-skills
  sync_skills "$skills_dir"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would sync $label environment -> $base_home"
  else
    echo "Synced $label environment -> $base_home"
  fi
}

cleanup_host_overlaps() {
  local host_skills="$HOST_HOME/.agents/skills"
  local removed=0

  for s in "${OVERLAPPING_LEGACY_SKILLS[@]}"; do
    if [[ -L "$host_skills/$s" ]]; then
      run_op rm -f "$host_skills/$s"
      removed=$((removed + 1))
    fi
  done

  if [[ -d "$HOST_HOME/.gemini/config/skills" ]]; then
    for s in "${OMARCHY_SKILLS[@]}"; do
      if [[ -L "$host_skills/$s" && -e "$HOST_HOME/.gemini/config/skills/$s" ]]; then
        run_op rm -f "$host_skills/$s"
        removed=$((removed + 1))
      fi
    done
  fi

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would clean $removed overlapping/duplicate symlinks in $host_skills (grilling preserved)"
  else
    echo "Cleaned $removed overlapping/duplicate symlinks in $host_skills (grilling preserved)"
  fi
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

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] Complete. No files were modified."
else
  echo "Done. Verifying core links:"
  ls -l "$HOST_HOME/.gemini/AGENTS.md" "$HOST_HOME/.gemini/config/agents/comment-sicko.md" "$HOST_HOME/.agents/skills/poteto-mode"
fi
