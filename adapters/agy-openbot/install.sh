#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/install.sh [OPTIONS]

Synchronizes agent-stack v3.1 Hybrid Physical 2-Layer core across Host and OpenBot Sandbox:
  - config/GLOBAL_AGENTS.md -> ~/.gemini/AGENTS.md (+ sandbox)
  - core/rules/PRINCIPLES.md -> ~/.agents/PRINCIPLES.md (+ sandbox)
  - clean skills.json -> ~/.gemini/config/skills.json (+ sandbox)
  - pstack/agents/comment-sicko.md -> ~/.gemini/config/agents/comment-sicko.md (+ sandbox)
  - config/pstack-models.md -> ~/.agents/pstack-models.md + ~/.pstack/models.md (+ sandbox)
  - 33 curated manifest skills (core/skills/manifest.json) -> ~/.agents/skills/ (+ sandbox + OpenBot/Agents/agent-*)
  - Optional per-bot scoping when $OPENBOT_HOME/OpenBot/Agents/agent-roles.json maps agent-<uuid> -> role
  - Cleans stale pruned pstack symlinks, legacy overlaps, and duplicate omarchy* symlinks (preserves grilling)

Options:
  --isolate-host-plugins  Move global vercel-plugin and data-agent-kit-plugin from
                          ~/.gemini/config/plugins/ to ~/.gemini/config/plugins-disabled/
                          (cuts ~22.7k Turn-1 cold token tax; opt-in per project).
  --dry-run               Preview all planned actions without modifying any files or symlinks.
  -h, --help              Show this help message and exit.

Environment overrides:
  AGENT_STACK_HOME        Override host home directory (default: $HOME)
  OPENBOT_SANDBOX_HOME    Override OpenBot sandbox home (default: $AGENT_STACK_HOME/Work/openbot-sandbox/home)
EOF
}

DRY_RUN=0
ISOLATE_PLUGINS=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --isolate-host-plugins)
      ISOLATE_PLUGINS=1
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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MANIFEST="$REPO_ROOT/core/skills/manifest.json"
COMMENT_SICKO_SRC="$REPO_ROOT/pstack/agents/comment-sicko.md"
GLOBAL_AGENTS_SRC="$REPO_ROOT/config/GLOBAL_AGENTS.md"
PRINCIPLES_SRC="$REPO_ROOT/core/rules/PRINCIPLES.md"
MODELS_SRC="$REPO_ROOT/config/pstack-models.md"

HOST_HOME="${AGENT_STACK_HOME:-$HOME}"
OPENBOT_HOME="${OPENBOT_SANDBOX_HOME:-$HOST_HOME/Work/openbot-sandbox/home}"

OVERLAPPING_LEGACY_SKILLS=(
  "handoff"
  "systematic-debugging"
  "test-driven-development"
  "verification-before-completion"
  "slice-grill"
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

BLOATED_GLOBAL_PLUGINS=(
  "vercel-plugin"
  "data-agent-kit-plugin"
)

run_op() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    return 0
  fi
  "$@"
}

sync_profile_skills() {
  local dest="$1"
  local profile="$2"
  run_op mkdir -p "$dest"

  # Remove stale/pruned symlinks previously installed from agent-stack
  if [[ -d "$dest" ]]; then
    for existing in "$dest"/*; do
      [[ -L "$existing" ]] || continue
      [[ "$(basename "$existing")" == "grilling" ]] && continue
      local target
      target="$(readlink "$existing" || true)"
      if [[ "$target" == *"/agent-stack/pstack/skills/"* || "$target" == *"/agent-stack/custom-skills/"* || "$target" == *"/agent-stack/core/skills/"* ]]; then
        run_op rm -f "$existing"
      fi
    done
  fi

  local pairs
  pairs="$(python3 - "$MANIFEST" "$REPO_ROOT" "$profile" <<'PY'
import json, os, sys
manifest = json.load(open(sys.argv[1], encoding="utf-8"))
root = sys.argv[2]
profile = sys.argv[3]
groups = manifest["profiles"].get(profile)
if not groups:
    raise SystemExit(f"Unknown skill profile: {profile}")
seen = set()
for g in groups:
    for item in manifest["groups"][g]:
        name = item["name"]
        src = os.path.join(root, item["source"])
        if not os.path.isfile(os.path.join(src, "SKILL.md")):
            raise SystemExit(f"Missing SKILL.md for {name}: {src}")
        if name in seen:
            continue
        seen.add(name)
        print(f"{name}\t{src}")
PY
)"

  local count=0
  while IFS=$'\t' read -r skill_name skill_src; do
    [[ -z "${skill_name:-}" ]] && continue
    run_op ln -sfn "$skill_src" "$dest/$skill_name"
    count=$((count + 1))
  done <<< "$pairs"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would link $count curated skills (profile=$profile) -> $dest"
  else
    echo "Linked $count curated skills (profile=$profile) -> $dest"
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

  run_op rm -f "$gemini_dir/AGENTS.md"
  run_op ln -sfn "$GLOBAL_AGENTS_SRC" "$gemini_dir/AGENTS.md"
  run_op ln -sfn "$PRINCIPLES_SRC" "$base_home/.agents/PRINCIPLES.md"

  if [[ "$DRY_RUN" -eq 0 ]]; then
    rm -f "$gemini_cfg_dir/skills.json"
    printf '{"entries":[{"path":"%s"}]}\n' "$skills_dir" > "$gemini_cfg_dir/skills.json"
  fi

  run_op ln -sfn "$COMMENT_SICKO_SRC" "$gemini_agents_dir/comment-sicko.md"
  run_op cp "$MODELS_SRC" "$base_home/.agents/pstack-models.md"
  run_op ln -sfn "$base_home/.agents/pstack-models.md" "$base_home/.pstack/models.md"

  sync_profile_skills "$skills_dir" "all"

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

isolate_host_plugins() {
  local plugins_dir="$HOST_HOME/.gemini/config/plugins"
  local disabled_dir="$HOST_HOME/.gemini/config/plugins-disabled"
  [[ -d "$plugins_dir" ]] || return 0

  local moved=0
  for p in "${BLOATED_GLOBAL_PLUGINS[@]}"; do
    if [[ -e "$plugins_dir/$p" ]]; then
      run_op mkdir -p "$disabled_dir"
      if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "[dry-run] Would move $plugins_dir/$p -> $disabled_dir/$p"
      else
        if [[ -e "$disabled_dir/$p" ]]; then
          echo "Skipped $p (already present in $disabled_dir/$p)"
        else
          mv "$plugins_dir/$p" "$disabled_dir/$p"
          echo "Isolated global plugin $p -> $disabled_dir/$p"
        fi
      fi
      moved=$((moved + 1))
    fi
  done
  if [[ "$moved" -eq 0 ]]; then
    echo "Host global plugins already isolated (vercel-plugin / data-agent-kit-plugin not in global plugins/)"
  fi
}

sync_environment "$HOST_HOME" "host"
cleanup_host_overlaps

if [[ "$ISOLATE_PLUGINS" -eq 1 ]]; then
  isolate_host_plugins
fi

if [[ -d "$OPENBOT_HOME" ]]; then
  sync_environment "$OPENBOT_HOME" "openbot-sandbox"

  OPENBOT_AGENTS_DIR="$OPENBOT_HOME/OpenBot/Agents"
  ROLE_MAP="$OPENBOT_AGENTS_DIR/agent-roles.json"
  if [[ -d "$OPENBOT_AGENTS_DIR" ]]; then
    for agent_dir in "$OPENBOT_AGENTS_DIR"/agent-*; do
      [[ -d "$agent_dir" ]] || continue
      agent_base="$(basename "$agent_dir")"
      agent_profile="all"
      if [[ -f "$ROLE_MAP" ]]; then
        mapped="$(jq -r --arg k "$agent_base" '.[$k] // "all"' "$ROLE_MAP" 2>/dev/null || echo "all")"
        if [[ "$mapped" == "orchestrator" || "$mapped" == "swe" || "$mapped" == "harness" || "$mapped" == "ds" ]]; then
          agent_profile="$mapped"
        fi
      fi
      sync_profile_skills "$agent_dir/.agents/skills" "$agent_profile"
    done
  fi
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "[dry-run] Complete. No files were modified."
else
  echo "Done. Verifying core links:"
  ls -l "$HOST_HOME/.gemini/AGENTS.md" "$HOST_HOME/.gemini/config/agents/comment-sicko.md" "$HOST_HOME/.agents/PRINCIPLES.md" "$HOST_HOME/.agents/skills/intent-grill"
fi
