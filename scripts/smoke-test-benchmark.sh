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

echo "=== agent-stack v2.1 Smoke Test & Benchmark ==="

# 1. Upstream Integrity & CI (20 pts: 5 x 4)
check 4 "Upstream backnotprop/pstack has 60 skills" test "$(ls -1 "$REPO_ROOT/pstack/skills" | wc -l)" -eq 60
check 4 "New upstream skills present (correct, statechart, create-formal-verification-skill, poteto-help)" bash -c "test -f '$REPO_ROOT/pstack/skills/correct/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/statechart/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/create-formal-verification-skill/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/poteto-help/SKILL.md'"
check 4 "Official Antigravity adapter & comment-sicko exist" bash -c "test -f '$REPO_ROOT/pstack/docs/harness/antigravity.md' && test -f '$REPO_ROOT/pstack/agents/comment-sicko.md'"
check 4 "GitHub Actions CI workflow exists (.github/workflows/ci.yml)" test -f "$REPO_ROOT/.github/workflows/ci.yml"
check 4 "Personal custom-skills/ layer exists with README" test -f "$REPO_ROOT/custom-skills/README.md"

# 2. Host & Sandbox Symmetry (24 pts: 6 x 4)
CUSTOM_COUNT="$(find "$REPO_ROOT/custom-skills" -mindepth 2 -maxdepth 2 -name SKILL.md 2>/dev/null | wc -l)"
EXPECTED_HOST_SKILLS=$((60 + CUSTOM_COUNT + 1))

check 4 "Host ~/.gemini/AGENTS.md links to agent-stack/config/GLOBAL_AGENTS.md (non-Nix)" test "$(readlink -f "$HOST_HOME/.gemini/AGENTS.md")" = "$REPO_ROOT/config/GLOBAL_AGENTS.md"
check 4 "OpenBot sandbox .gemini/AGENTS.md matches Host identically" test "$(readlink -f "$OPENBOT_HOME/.gemini/AGENTS.md")" = "$REPO_ROOT/config/GLOBAL_AGENTS.md"
check 4 "Stale ~/AGENTS.md (Keenable conflict) absent" test ! -e "$HOST_HOME/AGENTS.md"
check 4 "Host & Sandbox skills.json are valid JSON and non-Nix" bash -c "jq -e '.entries[0].path' '$HOST_HOME/.gemini/config/skills.json' && jq -e '.entries[0].path' '$OPENBOT_HOME/.gemini/config/skills.json' && test ! -L '$HOST_HOME/.gemini/config/skills.json'"
check 4 "comment-sicko registered globally in Host & Sandbox" bash -c "test -f '$HOST_HOME/.gemini/config/agents/comment-sicko.md' && test -f '$OPENBOT_HOME/.gemini/config/agents/comment-sicko.md'"
check 4 "Host ~/.agents/skills has 60 pstack + custom + grilling ($EXPECTED_HOST_SKILLS total), zero overlaps/dupes" bash -c "test \$(ls -1 '$HOST_HOME/.agents/skills' | wc -l) -eq $EXPECTED_HOST_SKILLS && test -L '$HOST_HOME/.agents/skills/grilling' && test ! -e '$HOST_HOME/.agents/skills/test-driven-development' && test ! -e '$HOST_HOME/.agents/skills/omarchy'"

# 3. OpenBot 2-Bot & Tier Config (16 pts: 4 x 4)
check 4 "openbot/bots.json valid JSON with exactly 2 bots (@poteto, @interrogator)" bash -c "test \$(jq '.bots | length' '$REPO_ROOT/openbot/bots.json') -eq 2 && jq -e '.bots[] | select(.handle == \"@poteto\")' '$REPO_ROOT/openbot/bots.json' && jq -e '.bots[] | select(.handle == \"@interrogator\")' '$REPO_ROOT/openbot/bots.json'"
check 4 "Only 2 OpenBot prompt files exist (poteto.md, interrogator.md)" bash -c "test \$(ls -1 '$REPO_ROOT/openbot/prompts' | wc -l) -eq 2 && test -f '$REPO_ROOT/openbot/prompts/poteto.md' && test -f '$REPO_ROOT/openbot/prompts/interrogator.md'"
check 4 "All OpenBot per-agent dirs have >= 60 skills and zero broken symlinks" bash -c "for d in '$OPENBOT_HOME/OpenBot/Agents'/agent-*; do test -d \"\$d\" || continue; test \$(ls -1 \"\$d/.agents/skills\" | wc -l) -ge 60 || exit 1; find \"\$d/.agents/skills\" -xtype l | grep -q . && exit 1 || true; done"
check 4 "Model config uses only valid Antigravity tiers (zero raw vendor slugs)" bash -c "! grep -Eq 'claude-|gemini-|gpt-|grok-' '$HOST_HOME/.agents/pstack-models.md' && test -f '$OPENBOT_HOME/.agents/pstack-models.md'"

# 4. E2E Workspace, Feature Map, Gardening Queue & Git Pre-Commit Hook (25 pts: 8 + 8 + 9)
TMP_WS="$(mktemp -d /tmp/agent-stack-smoke-XXXXXX)"
TMP_BRAIN="$(mktemp -d /tmp/agent-stack-brain-XXXXXX)"
EVAL_DIR=""
cleanup() {
  rm -rf "$TMP_WS" "$TMP_BRAIN"
  if [[ -n "$EVAL_DIR" && -d "$EVAL_DIR" ]]; then
    rm -rf "$EVAL_DIR"
  fi
}
trap cleanup EXIT

git -C "$TMP_WS" init -q
git -C "$TMP_WS" config user.email "test@local.invalid"
git -C "$TMP_WS" config user.name "Test"

check 8 "init-workspace.sh scaffolds AGENTS, BRIEF, FEATURE_MAP, GARDENING_QUEUE + pre-commit hook" bash -c "bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_WS' && test -f '$TMP_WS/AGENTS.md' && test -f '$TMP_WS/handoff/BRIEF.md' && test -f '$TMP_WS/handoff/GARDENING_QUEUE.md' && test -f '$TMP_WS/docs/FEATURE_MAP.md' && test -x '$TMP_WS/.git/hooks/pre-commit'"
check 8 "Clean commit succeeds through managed Git pre-commit hygiene hook" bash -c "git -C '$TMP_WS' add . && git -C '$TMP_WS' commit -q -m init && bash '$REPO_ROOT/scripts/verify-hygiene.sh' '$TMP_WS'"

SYNTH_MARKER="@$(printf '%s.%s.%s' 'pytest' 'mark' 'skip')"
SYNTH_BODY="$(printf '%s %s' 'assert' 'True')"
check 9 "Managed Git pre-commit hook BLOCKS anti-cheat skip + tautological assertion commit (negative test)" bash -c "printf 'import pytest\n%s\ndef test_x(): %s\n' '$SYNTH_MARKER' '$SYNTH_BODY' > '$TMP_WS/test_cheat.py' && git -C '$TMP_WS' add test_cheat.py && ! git -C '$TMP_WS' commit -q -m cheat"

# 5. Transcript Mining & Anti-Bias Eval Sandbox (15 pts: 8 + 7)
mkdir -p "$TMP_BRAIN/conv-1/.system_generated/logs"
SYNTH_TOK="ghp_$(printf '1%.0s' {1..36})"
printf '{"message":"Command exited with code 2 HYGIENE GATE: FAIL token=%s"}\n{"message":"User: jangan lakukan itu lagi"}\n' "$SYNTH_TOK" > "$TMP_BRAIN/conv-1/.system_generated/logs/transcript.jsonl"

check 8 "mine-transcripts.py detects failure/correction signals and redacts secrets" bash -c "OUT=\$(python3 '$REPO_ROOT/scripts/mine-transcripts.py' --dir '$TMP_BRAIN' --json) && echo \"\$OUT\" | jq -e '.signal_counts.gate_failure >= 1 and .signal_counts.user_correction >= 1' && ! echo \"\$OUT\" | grep -q '1111111111'"

EVAL_OUT="$(bash "$REPO_ROOT/scripts/eval-sandbox.sh" 2>/dev/null || true)"
EVAL_DIR="$(printf '%s\n' "$EVAL_OUT" | sed -n 's/^SANDBOX_DIR=//p' | head -n 1)"
check 7 "eval-sandbox.sh creates neutral /tmp/work-task-* Git sandbox free of eval/test/grade tokens" bash -c "test -n '$EVAL_DIR' && test -d '$EVAL_DIR/.git' && ! basename '$EVAL_DIR' | grep -Eiq 'eval|test|bench|grade|pstack'"

echo "----------------------------------------------"
PCT=$(( SCORE * 100 / MAX_SCORE ))
echo "BENCHMARK SCORE: $SCORE / $MAX_SCORE ($PCT%)"
if [[ "$SCORE" -ne "$MAX_SCORE" ]]; then
  exit 1
fi
