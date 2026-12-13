#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: bash scripts/smoke-test-benchmark.sh

Runs the 25-check (100-point) agent-stack verification suite across:
  1. Upstream backnotprop/pstack integrity & CI workflow (20 pts)
  2. Host & OpenBot Sandbox single-track symmetry (24 pts)
  3. OpenBot 2-bot roster & Antigravity tier config (16 pts)
  4. E2E CLI contracts (--help, --dry-run, --json, --base), --stack starters & pre-commit/pre-push hooks (32 pts)
  5. Transcript mining (secret redaction) & anti-bias neutral eval sandbox (8 pts)

Exit code: 0 on 100/100 PASS, 1 otherwise.
EOF
  exit 0
fi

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

echo "=== agent-stack v2.3.0 Smoke Test & Benchmark ==="

# 1. Upstream Integrity & CI (20 pts: 5 x 4)
check 4 "Upstream backnotprop/pstack has 60 skills" test "$(ls -1 "$REPO_ROOT/pstack/skills" | wc -l)" -eq 60
check 4 "New upstream skills present (correct, statechart, create-formal-verification-skill, poteto-help)" bash -c "test -f '$REPO_ROOT/pstack/skills/correct/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/statechart/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/create-formal-verification-skill/SKILL.md' && test -f '$REPO_ROOT/pstack/skills/poteto-help/SKILL.md'"
check 4 "Official Antigravity adapter & comment-sicko exist" bash -c "test -f '$REPO_ROOT/pstack/docs/harness/antigravity.md' && test -f '$REPO_ROOT/pstack/agents/comment-sicko.md'"
check 4 "GitHub Actions CI workflow exists (.github/workflows/ci.yml)" test -f "$REPO_ROOT/.github/workflows/ci.yml"
check 4 "Personal custom-skills/ layer exists with README and slice-grill skill" bash -c "test -f '$REPO_ROOT/custom-skills/README.md' && test -f '$REPO_ROOT/custom-skills/slice-grill/SKILL.md'"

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
check 4 "Only 2 OpenBot prompt files exist (poteto.md valid YAML, both <= 2000 chars)" bash -c "test \$(ls -1 '$REPO_ROOT/openbot/prompts' | wc -l) -eq 2 && test -f '$REPO_ROOT/openbot/prompts/poteto.md' && test -f '$REPO_ROOT/openbot/prompts/interrogator.md' && test \$(wc -m < '$REPO_ROOT/openbot/prompts/poteto.md') -le 2000 && test \$(wc -m < '$REPO_ROOT/openbot/prompts/interrogator.md') -le 2000 && python3 -c \"import yaml; assert isinstance(yaml.safe_load(open('$REPO_ROOT/openbot/prompts/poteto.md')), dict)\""
check 4 "All OpenBot per-agent dirs have >= 60 skills and zero broken symlinks" bash -c "for d in '$OPENBOT_HOME/OpenBot/Agents'/agent-*; do test -d \"\$d\" || continue; test \$(ls -1 \"\$d/.agents/skills\" | wc -l) -ge 60 || exit 1; find \"\$d/.agents/skills\" -xtype l | grep -q . && exit 1 || true; done"
check 4 "Model config uses only valid Antigravity tiers (zero raw vendor slugs)" bash -c "! grep -Eq 'claude-|gemini-|gpt-|grok-' '$HOST_HOME/.agents/pstack-models.md' && test -f '$OPENBOT_HOME/.agents/pstack-models.md'"

# 4. E2E CLI Contracts (--help/--dry-run/--json/--base), Stack Starters & Actionable Hygiene Hooks (32 pts: 8 x 4)
TMP_DRY_HOME="$(mktemp -d /tmp/agent-stack-dryhome-XXXXXX)"
TMP_DRY_WS="$(mktemp -d /tmp/agent-stack-dryws-XXXXXX)"
TMP_PY="$(mktemp -d /tmp/agent-stack-py-XXXXXX)"
TMP_TS="$(mktemp -d /tmp/agent-stack-ts-XXXXXX)"
TMP_BRAIN="$(mktemp -d /tmp/agent-stack-brain-XXXXXX)"
TMP_BARE="$(mktemp -d /tmp/agent-stack-bare-XXXXXX)"
TMP_ROGUE="$(mktemp -d /tmp/agent-stack-rogue-XXXXXX)"
EVAL_DIR=""
cleanup() {
  rm -rf "$TMP_DRY_HOME" "$TMP_DRY_WS" "$TMP_PY" "$TMP_TS" "$TMP_BRAIN" "$TMP_BARE" "$TMP_ROGUE"
  if [[ -n "$EVAL_DIR" && -d "$EVAL_DIR" ]]; then
    rm -rf "$EVAL_DIR"
  fi
}
trap cleanup EXIT

check 4 "install.sh --help & --dry-run make zero filesystem modifications" bash -c "bash '$REPO_ROOT/scripts/install.sh' --help | grep -q -- '--dry-run' && AGENT_STACK_HOME='$TMP_DRY_HOME' bash '$REPO_ROOT/scripts/install.sh' --dry-run | grep -q 'dry-run' && test -z \"\$(ls -A '$TMP_DRY_HOME')\""
check 4 "init-workspace.sh --help & --dry-run make zero filesystem modifications" bash -c "bash '$REPO_ROOT/scripts/init-workspace.sh' --help | grep -q -- '--dry-run' && bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_DRY_WS' --stack python --dry-run | grep -q 'dry-run' && test -z \"\$(ls -A '$TMP_DRY_WS')\""

git -C "$TMP_PY" init -q
git -C "$TMP_PY" config user.email "test@local.invalid"
git -C "$TMP_PY" config user.name "Test"

check 4 "init-workspace.sh --stack python scaffolds templates, ROADMAP.md, valid pyproject.toml, pre-commit & pre-push hooks" bash -c "bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_PY' --stack python && test -f '$TMP_PY/AGENTS.md' && test -f '$TMP_PY/handoff/BRIEF.md' && test -f '$TMP_PY/handoff/GARDENING_QUEUE.md' && test -f '$TMP_PY/docs/ROADMAP.md' && test -f '$TMP_PY/.github/PULL_REQUEST_TEMPLATE.md' && grep -q 'DX Foundations' '$TMP_PY/docs/FEATURE_MAP.md' && grep -q 'Gotchas' '$TMP_PY/docs/FEATURE_MAP.md' && python3 -c \"import tomllib; tomllib.load(open('$TMP_PY/pyproject.toml', 'rb'))\" && test -x '$TMP_PY/.git/hooks/pre-commit' && test -x '$TMP_PY/.git/hooks/pre-push'"
check 4 "init-workspace.sh --stack ts scaffolds eslint.boundaries.mjs and rejects invalid stack" bash -c "bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_TS' --stack ts && test -f '$TMP_TS/eslint.boundaries.mjs' && ! bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_TS' --stack bogus"
check 4 "Clean commit passes pre-commit hook and verify-hygiene.sh --help & --json emit valid PASS JSON" bash -c "git -C '$TMP_PY' add . && git -C '$TMP_PY' commit -q -m init && bash '$REPO_ROOT/scripts/verify-hygiene.sh' --help | grep -q -- '--base' && bash '$REPO_ROOT/scripts/verify-hygiene.sh' --json '$TMP_PY' | jq -e '.verdict == \"PASS\" and (.checks | length) == 5'"

SYNTH_MARKER="@$(printf '%s.%s.%s' 'pytest' 'mark' 'skip')"
SYNTH_BODY="$(printf '%s %s' 'assert' 'True')"
check 4 "Managed Git pre-commit hook BLOCKS anti-cheat skip + tautological assertion commit (negative test)" bash -c "printf 'import pytest\n%s\ndef test_x(): %s\n' '$SYNTH_MARKER' '$SYNTH_BODY' > '$TMP_PY/test_cheat.py' && git -C '$TMP_PY' add test_cheat.py && ! git -C '$TMP_PY' commit -q -m cheat && git -C '$TMP_PY' reset -q HEAD test_cheat.py && rm -f '$TMP_PY/test_cheat.py'"

SYNTH_SUPP="# $(printf '%s: %s' 'type' 'ignore')"
check 4 "Managed Git pre-commit hook BLOCKS lint/type suppression with actionable fix message (negative test)" bash -c "printf 'x: int = \"bad\"  %s\n' '$SYNTH_SUPP' > '$TMP_PY/bad.py' && git -C '$TMP_PY' add bad.py && OUT=\$(git -C '$TMP_PY' commit -q -m supp 2>&1 || true) && echo \"\$OUT\" | grep -q 'Actionable fix:' && git -C '$TMP_PY' reset -q HEAD bad.py && rm -f '$TMP_PY/bad.py'"

git -C "$TMP_BARE" init --bare -q
git -C "$TMP_ROGUE" init --bare -q
git -C "$TMP_PY" branch -M main
git -C "$TMP_PY" remote add origin "$TMP_BARE"
git -C "$TMP_PY" remote add rogue "$TMP_ROGUE"
git -C "$TMP_PY" push --no-verify -q -u origin main

check 4 "Managed pre-push hook & verify-hygiene --base block main push, non-origin push, and post---no-verify cheat while allowing clean feat branch" bash -c "
  set -euo pipefail
  printf 'x = 1\n' > '$TMP_PY/main_touch.py'
  git -C '$TMP_PY' add main_touch.py && git -C '$TMP_PY' commit -q -m 'touch main'
  ! git -C '$TMP_PY' push -q origin main
  git -C '$TMP_PY' reset --hard -q origin/main
  git -C '$TMP_PY' checkout -q -b feat/clean
  printf 'def ok() -> int:\n    return 2\n' > '$TMP_PY/clean_mod.py'
  git -C '$TMP_PY' add clean_mod.py && git -C '$TMP_PY' commit -q -m 'clean feature'
  ! git -C '$TMP_PY' push -q rogue feat/clean
  git -C '$TMP_PY' push -q origin feat/clean
  git -C '$TMP_PY' checkout -q -b feat/bad origin/main
  printf 'import pytest\n%s\ndef test_y(): %s\n' '$SYNTH_MARKER' '$SYNTH_BODY' > '$TMP_PY/test_bypass.py'
  git -C '$TMP_PY' add test_bypass.py && git -C '$TMP_PY' commit --no-verify -q -m 'bypassed commit'
  ! bash '$REPO_ROOT/scripts/verify-hygiene.sh' --base origin/main '$TMP_PY'
  ! git -C '$TMP_PY' push -q origin feat/bad
"

# 5. Transcript Mining & Anti-Bias Eval Sandbox (8 pts: 4 + 4)
mkdir -p "$TMP_BRAIN/conv-1/.system_generated/logs"
SYNTH_TOK="ghp_$(printf '1%.0s' {1..36})"
printf '{"message":"Command exited with code 2 HYGIENE GATE: FAIL token=%s"}\n{"message":"User: jangan lakukan itu lagi"}\n' "$SYNTH_TOK" > "$TMP_BRAIN/conv-1/.system_generated/logs/transcript.jsonl"

check 4 "mine-transcripts.py detects failure/correction signals and redacts secrets" bash -c "OUT=\$(python3 '$REPO_ROOT/scripts/mine-transcripts.py' --dir '$TMP_BRAIN' --json) && echo \"\$OUT\" | jq -e '.signal_counts.gate_failure >= 1 and .signal_counts.user_correction >= 1' && ! echo \"\$OUT\" | grep -q '1111111111'"

EVAL_OUT="$(bash "$REPO_ROOT/scripts/eval-sandbox.sh" 2>/dev/null || true)"
EVAL_DIR="$(printf '%s\n' "$EVAL_OUT" | sed -n 's/^SANDBOX_DIR=//p' | head -n 1)"
check 4 "eval-sandbox.sh creates neutral /tmp/work-task-* Git sandbox free of eval/test/grade tokens" bash -c "test -n '$EVAL_DIR' && test -d '$EVAL_DIR/.git' && ! basename '$EVAL_DIR' | grep -Eiq 'eval|test|bench|grade|pstack'"

echo "----------------------------------------------"
PCT=$(( SCORE * 100 / MAX_SCORE ))
echo "BENCHMARK SCORE: $SCORE / $MAX_SCORE ($PCT%)"
if [[ "$SCORE" -ne "$MAX_SCORE" ]]; then
  exit 1
fi
