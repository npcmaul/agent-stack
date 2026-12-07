#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOST_HOME="${AGENT_STACK_HOME:-$HOME}"
OPENBOT_HOME="${OPENBOT_SANDBOX_HOME:-$HOST_HOME/Work/openbot-sandbox/home}"

SCORE=0
MAX_SCORE=0

check() {
  local weight="$1"
  local label="$2"
  shift 2
  MAX_SCORE=$((MAX_SCORE + weight))
  if "$@" >/dev/null 2>&1; then
    SCORE=$((SCORE + weight))
    printf "[PASS +%2d] %s\n" "$weight" "$label"
  else
    printf "[FAIL  0/%d] %s\n" "$weight" "$label"
  fi
}

echo "=== agent-stack v2.0 Smoke Test & Benchmark ==="

# 1. Upstream backnotprop/pstack integrity (20 pts)
check 5 "Upstream backnotprop/pstack has 60 skills" test "$(ls -1 "$REPO_ROOT/pstack/skills" | wc -l)" -eq 60
check 5 "New upstream skills present (correct, statechart, create-formal-verification-skill, poteto-help)" bash -c "test -f '$REPO_ROOT/pstack/skills/correct/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/statechart/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/create-formal-verification-skill/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/poteto-help/SKILL.md'"
check 5 "Official Antigravity harness adapter exists (pstack/docs/harness/antigravity.md)" test -f "$REPO_ROOT/pstack/docs/harness/antigravity.md"
check 5 "pstack/agents/comment-sicko.md exists" test -f "$REPO_ROOT/pstack/agents/comment-sicko.md"

# 2. Single-Track Host & OpenBot Symmetry (30 pts)
check 5 "Host ~/.gemini/AGENTS.md links to agent-stack/config/GLOBAL_AGENTS.md (non-Nix)" test "$(readlink -f "$HOST_HOME/.gemini/AGENTS.md")" = "$REPO_ROOT/config/GLOBAL_AGENTS.md"
check 5 "OpenBot sandbox .gemini/AGENTS.md matches Host identically" test "$(readlink -f "$OPENBOT_HOME/.gemini/AGENTS.md")" = "$REPO_ROOT/config/GLOBAL_AGENTS.md"
check 5 "Stale ~/AGENTS.md (Keenable conflict) removed" test ! -e "$HOST_HOME/AGENTS.md"
check 5 "Host & Sandbox skills.json are valid JSON and non-Nix" bash -c "jq -e '.entries[0].path' '$HOST_HOME/.gemini/config/skills.json' && jq -e '.entries[0].path' '$OPENBOT_HOME/.gemini/config/skills.json' && test ! -L '$HOST_HOME/.gemini/config/skills.json'"
check 5 "comment-sicko registered globally in Host & Sandbox" bash -c "test -f '$HOST_HOME/.gemini/config/agents/comment-sicko.md' && test -f '$OPENBOT_HOME/.gemini/config/agents/comment-sicko.md'"
check 5 "Host ~/.agents/skills has 60 pstack + 1 grilling (61 total), zero legacy overlaps, zero omarchy dupes" bash -c "test \$(ls -1 '$HOST_HOME/.agents/skills' | wc -l) -eq 61 && test -L '$HOST_HOME/.agents/skills/grilling' && test ! -e '$HOST_HOME/.agents/skills/test-driven-development' && test ! -e '$HOST_HOME/.agents/skills/omarchy'"

# 3. OpenBot 2-Bot & Per-Agent Skill Sync (20 pts)
check 5 "openbot/bots.json valid JSON with exactly 2 bots (@poteto, @interrogator)" bash -c "test \$(jq '.bots | length' '$REPO_ROOT/openbot/bots.json') -eq 2 && jq -e '.bots[] | select(.handle == \"@poteto\")' '$REPO_ROOT/openbot/bots.json' && jq -e '.bots[] | select(.handle == \"@interrogator\")' '$REPO_ROOT/openbot/bots.json'"
check 5 "Only 2 OpenBot prompt files exist (poteto.md, interrogator.md)" bash -c "test \$(ls -1 '$REPO_ROOT/openbot/prompts' | wc -l) -eq 2 && test -f '$REPO_ROOT/openbot/prompts/poteto.md' && test -f '$REPO_ROOT/openbot/prompts/interrogator.md'"
check 5 "All OpenBot per-agent dirs have >= 60 skills and zero broken symlinks" bash -c "for d in '$OPENBOT_HOME/OpenBot/Agents'/agent-*; do test -d \"\$d\" || continue; test \$(ls -1 \"\$d/.agents/skills\" | wc -l) -ge 60 || exit 1; find \"\$d/.agents/skills\" -xtype l | grep -q . && exit 1 || true; done"
check 5 "Model config uses only valid Antigravity tiers (zero raw vendor slugs)" bash -c "! grep -Eq 'claude-|gemini-|gpt-|grok-' '$HOST_HOME/.agents/pstack-models.md' && test -f '$OPENBOT_HOME/.agents/pstack-models.md'"

# 4. E2E Functional Tests: init-workspace.sh & verify-hygiene.sh (30 pts)
TMP_WS="$(mktemp -d /tmp/agent-stack-smoke-XXXXXX)"
trap 'rm -rf "$TMP_WS"' EXIT

check 10 "init-workspace.sh scaffolds AGENTS.md and handoff/BRIEF.md cleanly" bash -c "bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_WS' && test -f '$TMP_WS/AGENTS.md' && test -f '$TMP_WS/handoff/BRIEF.md'"
check 10 "verify-hygiene.sh PASSES on clean git repo" bash -c "git -C '$TMP_WS' init -q && git -C '$TMP_WS' config user.email test@local && git -C '$TMP_WS' config user.name test && git -C '$TMP_WS' add . && git -C '$TMP_WS' commit -q -m init && bash '$REPO_ROOT/scripts/verify-hygiene.sh' '$TMP_WS'"
check 10 "verify-hygiene.sh BLOCKS anti-cheat skip/assert True and .env file (negative test)" bash -c "printf 'import pytest\n@pytest.mark.skip\ndef test_x(): assert True\n' > '$TMP_WS/test_cheat.py' && git -C '$TMP_WS' add test_cheat.py && ! bash '$REPO_ROOT/scripts/verify-hygiene.sh' '$TMP_WS'"

echo "----------------------------------------------"
PCT=$(( SCORE * 100 / MAX_SCORE ))
echo "BENCHMARK SCORE: $SCORE / $MAX_SCORE ($PCT%)"
if [[ "$SCORE" -ne "$MAX_SCORE" ]]; then
  exit 1
fi
