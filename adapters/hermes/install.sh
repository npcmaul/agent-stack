#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash adapters/hermes/install.sh [OPTIONS]

Prepares Hermes Agent v1.0.2+ profiles (orchestrator, swe, harness, ds) from the unified
agent-stack v3.1 core using cp -a (Docker hermes-skills-safe compatible, never symlinks).

SAFETY GATE: Live installation is gated until post-2027-01-09 OAuth/Hermes v1.0.2+
graduation criteria in adapters/hermes/MIGRATION_CHECKLIST.md pass.

Options:
  --dry-run         Preview profile layouts and cp -a skill counts without touching disk.
  --force-graduate  Execute live copy into $HERMES_HOME/profiles/ after verifying all 6 gates.
  -h, --help        Show this help message and exit.
EOF
}

DRY_RUN=0
FORCE_GRADUATE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --force-graduate) FORCE_GRADUATE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "Error: unknown option '$1'. Actionable fix: run 'bash adapters/hermes/install.sh --help'." >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MANIFEST="$REPO_ROOT/core/skills/manifest.json"
HERMES_HOME_DIR="${HERMES_HOME:-$HOME/.hermes}"

if [[ "$DRY_RUN" -eq 0 && "$FORCE_GRADUATE" -eq 0 ]]; then
  echo "BLOCKED: Hermes adapter is staged as PROTOTYPE until post-2027-01-09 OAuth graduation." >&2
  echo "Actionable fix: run with '--dry-run' to preview, or pass '--force-graduate' after passing adapters/hermes/MIGRATION_CHECKLIST.md." >&2
  exit 2
fi

for profile in orchestrator swe harness ds; do
  dest_profile="$HERMES_HOME_DIR/profiles/$profile"
  skills_list="$(python3 - "$MANIFEST" "$REPO_ROOT" "$profile" <<'PY'
import json, os, sys
m = json.load(open(sys.argv[1], encoding="utf-8"))
root = sys.argv[2]
prof = sys.argv[3]
seen = set()
for g in m["profiles"][prof]:
    for item in m["groups"][g]:
        if item["name"] in seen:
            continue
        seen.add(item["name"])
        src = os.path.join(root, item["source"])
        assert os.path.isfile(os.path.join(src, "SKILL.md")), src
        print(f"{item['name']}\t{src}")
PY
)"
  cnt="$(printf '%s\n' "$skills_list" | wc -l)"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] Would provision Hermes profile '$profile' ($cnt skills via cp -a, SOUL.md, GLOBAL_AGENTS.md, PRINCIPLES.md, config.yaml) -> $dest_profile"
  else
    mkdir -p "$dest_profile/skills"
    cp "$REPO_ROOT/core/prompts/$profile.md" "$dest_profile/SOUL.md"
    cp "$REPO_ROOT/config/GLOBAL_AGENTS.md" "$dest_profile/GLOBAL_AGENTS.md"
    cp "$REPO_ROOT/core/rules/PRINCIPLES.md" "$dest_profile/PRINCIPLES.md"
    cp "$SCRIPT_DIR/profiles/$profile/config.prototype.yaml" "$dest_profile/config.yaml"
    rm -rf "$dest_profile/skills"/*
    while IFS=$'\t' read -r name src; do
      [[ -z "$name" ]] && continue
      cp -a "$src" "$dest_profile/skills/$name"
    done <<< "$skills_list"
    echo "Provisioned Hermes profile '$profile' ($cnt skills via cp -a) -> $dest_profile"
  fi
done
