#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  cat <<'EOF'
Usage: bash scripts/smoke-test-benchmark.sh

Runs the 30-check (100-point) agent-stack v3.1 verification suite across:
  1. Unified Core, 33-Skill Manifest, Contracts & CI (20 pts)
  2. Host & OpenBot Sandbox Symmetry (18 pts)
  3. 4-Bot Dual-Tier Gemini Roster, Prompts & Hermes Adapter Readiness (15 pts)
  4. E2E CLI Contracts, 90% Resource Guard, Stack Starters & Adversarial Hygiene Gates (39 pts)
  5. Transcript Mining & Anti-Bias Eval Sandbox (8 pts)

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

echo "=== agent-stack v3.1 Smoke Test & Benchmark ==="

# 1. Unified Core, 33-Skill Manifest, Contracts & CI (20 pts: 2x4 + 4x3)
check 4 "33-skill manifest valid across 5 groups, zero dupes, authored SKILL.md <= 180 lines" python3 -c "
import json, os
m = json.load(open('$REPO_ROOT/core/skills/manifest.json'))
seen = set()
for g, items in m['groups'].items():
    for it in items:
        p = os.path.join('$REPO_ROOT', it['source'], 'SKILL.md')
        assert os.path.isfile(p), p
        if it['source'].startswith('core/'):
            assert len(open(p).readlines()) <= 180, p
        assert it['name'] not in seen
        seen.add(it['name'])
assert len(seen) == 33, len(seen)
"
check 4 "Authored core/skills modules (motion-craft, gtm-growth-loop, skill-creator) omit disable-model-invocation" python3 -c "
import json, os, re
m = json.load(open('$REPO_ROOT/core/skills/manifest.json'))
for items in m['groups'].values():
    for it in items:
        if not it['source'].startswith('core/'):
            continue
        p = os.path.join('$REPO_ROOT', it['source'], 'SKILL.md')
        txt = open(p, encoding='utf-8').read()
        fm = re.match(r'^---\n(.*?)\n---', txt, re.S)
        assert fm, p
        assert 'disable-model-invocation' not in fm.group(1), p
"
check 3 "Vendored pstack/ upstream intact (60 skills, antigravity.md, comment-sicko.md)" bash -c "test \$(ls -1 '$REPO_ROOT/pstack/skills' | wc -l) -eq 60 && test -f '$REPO_ROOT/pstack/docs/harness/antigravity.md' && test -f '$REPO_ROOT/pstack/agents/comment-sicko.md'"
check 3 "Core JSON schemas valid (branch-handoff.schema.json, review.schema.json)" bash -c "jq -e '.required | index(\"fact_fingerprints_sha256\")' '$REPO_ROOT/core/contracts/branch-handoff.schema.json' && jq -e '.required | index(\"verdict\")' '$REPO_ROOT/core/contracts/review.schema.json'"
check 3 "DESIGN_TEMPLATE.md has valid YAML frontmatter (tokens, taste_dials, design_genre) & <= 120 lines" python3 -c "
import re, yaml
txt = open('$REPO_ROOT/core/contracts/DESIGN_TEMPLATE.md').read()
assert len(txt.splitlines()) <= 120
fm = yaml.safe_load(re.match(r'^---\n(.*?)\n---', txt, re.S).group(1))
assert fm['design_genre'] in ('quiet', 'character', 'atmosphere', 'data', 'loud')
assert set(fm['taste_dials']) == {'DESIGN_VARIANCE', 'MOTION_INTENSITY', 'VISUAL_DENSITY'}
assert 'oklch' in fm['tokens']['color']['accent']
"
check 3 "CI workflow, PRINCIPLES.md & UPSTREAM_SOURCES.md exist" bash -c "test -f '$REPO_ROOT/.github/workflows/ci.yml' && test -f '$REPO_ROOT/core/rules/PRINCIPLES.md' && test -f '$REPO_ROOT/vendor/UPSTREAM_SOURCES.md'"

# 2. Host & OpenBot Sandbox Symmetry (18 pts: 6 x 3)
EXPECTED_HOST_SKILLS=34 # 33 curated manifest skills + preserved grilling
check 3 "Host ~/.gemini/AGENTS.md links to config/GLOBAL_AGENTS.md (<= 60 lines, non-Nix)" bash -c "test \"\$(readlink -f '$HOST_HOME/.gemini/AGENTS.md')\" = '$REPO_ROOT/config/GLOBAL_AGENTS.md' && test \$(wc -l < '$REPO_ROOT/config/GLOBAL_AGENTS.md') -le 60"
check 3 "OpenBot sandbox .gemini/AGENTS.md & PRINCIPLES.md match Host identically" bash -c "test \"\$(readlink -f '$OPENBOT_HOME/.gemini/AGENTS.md')\" = '$REPO_ROOT/config/GLOBAL_AGENTS.md' && test \"\$(readlink -f '$HOST_HOME/.agents/PRINCIPLES.md')\" = '$REPO_ROOT/core/rules/PRINCIPLES.md' && test \"\$(readlink -f '$OPENBOT_HOME/.agents/PRINCIPLES.md')\" = '$REPO_ROOT/core/rules/PRINCIPLES.md'"
check 3 "Stale ~/AGENTS.md absent" test ! -e "$HOST_HOME/AGENTS.md"
check 3 "Host & Sandbox skills.json are valid JSON and non-Nix" bash -c "jq -e '.entries[0].path' '$HOST_HOME/.gemini/config/skills.json' && jq -e '.entries[0].path' '$OPENBOT_HOME/.gemini/config/skills.json' && test ! -L '$HOST_HOME/.gemini/config/skills.json'"
check 3 "comment-sicko registered globally in Host & Sandbox" bash -c "test -f '$HOST_HOME/.gemini/config/agents/comment-sicko.md' && test -f '$OPENBOT_HOME/.gemini/config/agents/comment-sicko.md'"
check 3 "Host ~/.agents/skills has exact 33 curated skills + grilling ($EXPECTED_HOST_SKILLS total), zero pruned/legacy overlaps" bash -c "test \$(ls -1 '$HOST_HOME/.agents/skills' | wc -l) -eq $EXPECTED_HOST_SKILLS && test -L '$HOST_HOME/.agents/skills/grilling' && test -L '$HOST_HOME/.agents/skills/intent-grill' && test -L '$HOST_HOME/.agents/skills/taste-frontend' && test ! -e '$HOST_HOME/.agents/skills/make-bot-ui' && test ! -e '$HOST_HOME/.agents/skills/ketchup-video' && test ! -e '$HOST_HOME/.agents/skills/omarchy'"

# 3. 4-Bot Dual-Tier Gemini Roster, Prompts & Hermes Adapter Readiness (15 pts: 5 x 3)
check 3 "adapters/agy-openbot/bots.json valid 4-bot dual-tier Gemini roster (L1 Neon XHigh vs L2 Orchestrator Carbon, 90% envelope)" jq -e '
  (.bots | length) == 4 and
  .host_constraints.max_utilization_pct == 90 and
  .host_constraints.warn_ram_pct == 80 and
  (.bots[] | select(.handle == "@orchestrator" and .model_family == "gemini" and .model == "gemini-4-neon-xhigh")) and
  ([.bots[] | select(.layer == 2 and .model_family == "gemini" and .model == "gemini-pro-orchestrator")] | length) == 3
' "$REPO_ROOT/adapters/agy-openbot/bots.json"
check 3 "Core prompts/rules/contracts are English-only, YAML <= 2000 chars, harness-agnostic, and CHANNEL_INSTRUCTIONS <= 2000 chars" python3 -c "
import glob, re, yaml
non_en = re.compile(r'\b(dan lain-lain|pola a|tahap|wajib|cabang|dilarang)\b', re.I)
ob_coupling = re.compile(r'\b(channel_assign|channel_result|channel_transfer|leadAgentId)\b')
for name in ('orchestrator', 'swe', 'harness', 'ds'):
    p = f'$REPO_ROOT/core/prompts/{name}.md'
    txt = open(p, encoding='utf-8').read()
    assert len(txt) <= 2000, f'{name}: {len(txt)} chars'
    assert isinstance(yaml.safe_load(txt), dict), name
    assert not ob_coupling.search(txt), f'OpenBot coupling in {p}'
    assert not non_en.search(txt), f'Non-English term in {p}'
for p in ['$REPO_ROOT/config/GLOBAL_AGENTS.md', '$REPO_ROOT/core/rules/PRINCIPLES.md', *glob.glob('$REPO_ROOT/core/contracts/*.md')]:
    txt = open(p, encoding='utf-8').read()
    assert not non_en.search(txt), f'Non-English term in {p}'
    assert not ob_coupling.search(txt), f'OpenBot coupling in {p}'
ci_p = '$REPO_ROOT/adapters/agy-openbot/CHANNEL_INSTRUCTIONS.md'
ci_txt = open(ci_p, encoding='utf-8').read()
assert len(ci_txt) <= 2000, f'CHANNEL_INSTRUCTIONS too long: {len(ci_txt)}'
for tok in ('leadAgentId', 'channel_assign', 'workspace:', 'channel_result'):
    assert tok in ci_txt, f'Missing {tok} in CHANNEL_INSTRUCTIONS.md'
"
check 3 "All OpenBot per-agent dirs synced cleanly (>= 15 skills, zero broken symlinks, zero pruned pstack links)" bash -c "for d in '$OPENBOT_HOME/OpenBot/Agents'/agent-*; do test -d \"\$d\" || continue; test \$(ls -1 \"\$d/.agents/skills\" | wc -l) -ge 15 || exit 1; test ! -e \"\$d/.agents/skills/make-bot-ui\" || exit 1; find \"\$d/.agents/skills\" -xtype l | grep -q . && exit 1 || true; done"
check 3 "Model tier config uses only valid Antigravity tiers (zero raw vendor slugs)" bash -c "! grep -Eq 'claude-|gemini-|gpt-|grok-' '$HOST_HOME/.agents/pstack-models.md' && test -f '$OPENBOT_HOME/.agents/pstack-models.md'"
check 3 "Hermes adapter valid 4-profile YAML, --dry-run succeeds, safety gate blocks ungraduated install, and --force-graduate copies rules & skills" bash -c "
  set -euo pipefail
  python3 -c \"import yaml; [yaml.safe_load(open(f'$REPO_ROOT/adapters/hermes/profiles/{p}/config.prototype.yaml')) for p in ('orchestrator','swe','harness','ds')]\"
  DRY_OUT=\$(bash '$REPO_ROOT/adapters/hermes/install.sh' --dry-run)
  printf '%s\n' \"\$DRY_OUT\" | grep -q 'dry-run'
  if bash '$REPO_ROOT/adapters/hermes/install.sh'; then exit 1; fi
  TMP_HERMES=\$(mktemp -d /tmp/agent-stack-hermes-XXXXXX)
  trap 'rm -rf \"\$TMP_HERMES\"' EXIT
  HERMES_HOME=\"\$TMP_HERMES\" bash '$REPO_ROOT/adapters/hermes/install.sh' --force-graduate >/dev/null
  for p in orchestrator swe harness ds; do
    test -f \"\$TMP_HERMES/profiles/\$p/SOUL.md\"
    test -f \"\$TMP_HERMES/profiles/\$p/config.yaml\"
    test -f \"\$TMP_HERMES/profiles/\$p/GLOBAL_AGENTS.md\"
    test -f \"\$TMP_HERMES/profiles/\$p/PRINCIPLES.md\"
    test -z \"\$(find \"\$TMP_HERMES/profiles/\$p/skills\" -type l)\"
  done
"

# 4. E2E CLI Contracts, 90% Resource Guard, Stack Starters & Adversarial Hygiene Gates (39 pts: 5x3 + 6x4)
TMP_DRY_HOME="$(mktemp -d /tmp/agent-stack-dryhome-XXXXXX)"
TMP_DRY_WS="$(mktemp -d /tmp/agent-stack-dryws-XXXXXX)"
TMP_HYB="$(mktemp -d /tmp/agent-stack-hyb-XXXXXX)"
TMP_DS="$(mktemp -d /tmp/agent-stack-ds-XXXXXX)"
TMP_BRAIN="$(mktemp -d /tmp/agent-stack-brain-XXXXXX)"
TMP_BARE="$(mktemp -d /tmp/agent-stack-bare-XXXXXX)"
TMP_ROGUE="$(mktemp -d /tmp/agent-stack-rogue-XXXXXX)"
TMP_WT="$(mktemp -d /tmp/agent-stack-wt-XXXXXX)"
TMP_ADV="$(mktemp -d /tmp/agent-stack-adv-XXXXXX)"
EVAL_DIR=""
cleanup() {
  rm -rf "$TMP_DRY_HOME" "$TMP_DRY_WS" "$TMP_HYB" "$TMP_DS" "$TMP_BRAIN" "$TMP_BARE" "$TMP_ROGUE" "$TMP_WT" "$TMP_ADV"
  if [[ -n "$EVAL_DIR" && -d "$EVAL_DIR" ]]; then
    rm -rf "$EVAL_DIR"
  fi
}
trap cleanup EXIT

check 3 "install.sh & init-workspace.sh --help/--dry-run/--init-git make zero filesystem modifications" bash -c "bash '$REPO_ROOT/scripts/install.sh' --help | grep -q -- '--isolate-host-plugins' && AGENT_STACK_HOME='$TMP_DRY_HOME' bash '$REPO_ROOT/scripts/install.sh' --dry-run | grep -q 'dry-run' && test -z \"\$(ls -A '$TMP_DRY_HOME')\" && bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_DRY_WS' --stack hybrid --init-git --dry-run | grep -q 'dry-run' && test -z \"\$(ls -A '$TMP_DRY_WS')\""

check 3 "resource-guard.sh enforces GREEN (<80% & swap <60% -> 2), WARN (85% -> 1), and BLOCKED (92% RAM or 60% swap -> exit 3)" bash -c "
  RESOURCE_GUARD_MEM_PCT_OVERRIDE=60 RESOURCE_GUARD_SWAP_PCT_OVERRIDE=59 bash '$REPO_ROOT/scripts/resource-guard.sh' --json | jq -e '.status == \"GREEN\" and .max_concurrent == 2' &&
  RESOURCE_GUARD_MEM_PCT_OVERRIDE=85 RESOURCE_GUARD_SWAP_PCT_OVERRIDE=10 bash '$REPO_ROOT/scripts/resource-guard.sh' --json | jq -e '.status == \"WARN\" and .max_concurrent == 1' &&
  (RESOURCE_GUARD_MEM_PCT_OVERRIDE=92 RESOURCE_GUARD_SWAP_PCT_OVERRIDE=10 bash '$REPO_ROOT/scripts/resource-guard.sh' --check-spawn >/dev/null 2>&1; test \$? -eq 3) &&
  (RESOURCE_GUARD_MEM_PCT_OVERRIDE=50 RESOURCE_GUARD_SWAP_PCT_OVERRIDE=60 bash '$REPO_ROOT/scripts/resource-guard.sh' --check-spawn >/dev/null 2>&1; test \$? -eq 3)
"

git -C "$TMP_HYB" init -q
git -C "$TMP_HYB" config user.email "test@local.invalid"
git -C "$TMP_HYB" config user.name "Test"

check 3 "init-workspace.sh --stack hybrid scaffolds DESIGN.md, FALSIFICATION_BRIEF, ROADMAP, eslint, pyproject, promptfoo, leakage test & hooks" bash -c "bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_HYB' --stack hybrid && test -f '$TMP_HYB/DESIGN.md' && test -f '$TMP_HYB/AGENTS.md' && test -f '$TMP_HYB/handoff/BRIEF.md' && test -f '$TMP_HYB/handoff/FALSIFICATION_BRIEF.md' && test -f '$TMP_HYB/docs/ROADMAP.md' && test -f '$TMP_HYB/eslint.boundaries.mjs' && test -f '$TMP_HYB/evals/promptfoo.yaml' && test -f '$TMP_HYB/tests/test_leakage_guard.py' && python3 -c \"import tomllib, yaml; tomllib.load(open('$TMP_HYB/pyproject.toml','rb')); yaml.safe_load(open('$TMP_HYB/evals/promptfoo.yaml'))\" && node --check '$TMP_HYB/eslint.boundaries.mjs' && test -x '$TMP_HYB/.git/hooks/pre-commit' && test -x '$TMP_HYB/.git/hooks/pre-push'"

SYNTH_MARKER="@$(printf '%s.%s.%s' 'pytest' 'mark' 'skip')"
SYNTH_BODY="$(printf '%s %s' 'assert' 'True')"
SYNTH_SUPP="# $(printf '%s: %s' 'type' 'ignore')"

check 3 "init-workspace.sh --stack python-ds --init-git bootstraps Git + active hooks on empty dir and rejects bogus stack" bash -c "
  set -euo pipefail
  bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_DS' --stack python-ds --init-git
  test -d '$TMP_DS/.git'
  test \"\$(git -C '$TMP_DS' symbolic-ref --short HEAD)\" = 'main'
  test -f '$TMP_DS/tests/test_leakage_guard.py'
  test -x '$TMP_DS/.git/hooks/pre-commit'
  test -x '$TMP_DS/.git/hooks/pre-push'
  git -C '$TMP_DS' config user.email test@local.invalid
  git -C '$TMP_DS' config user.name Test
  printf 'x: int = \"bad\"  %s\n' '$SYNTH_SUPP' > '$TMP_DS/bad_empty_init.py'
  git -C '$TMP_DS' add bad_empty_init.py
  if git -C '$TMP_DS' commit -q -m bad; then exit 1; fi
  if bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_DS' --stack bogus; then exit 1; fi
"

check 3 "Clean commit passes pre-commit hook and verify-hygiene.sh --json emits 6-check PASS JSON" bash -c "git -C '$TMP_HYB' add . && git -C '$TMP_HYB' commit -q -m init && bash '$REPO_ROOT/scripts/verify-hygiene.sh' --json '$TMP_HYB' | jq -e '.verdict == \"PASS\" and (.checks | length) == 6'"

SYNTH_HOME_LEAK="$(printf '/%s/%s/private' 'home' 'alice')"
SYNTH_EMDASH="$(printf '\xe2\x80\x94')"
SYNTH_OPENAI="$(printf '%s-%s-%s' 'sk' 'proj' "$(printf 'a%.0s' {1..24})")"
SYNTH_ANTHROPIC="$(printf '%s-%s-%s' 'sk' 'ant-api03' "$(printf 'b%.0s' {1..24})")"
SYNTH_GEMINI="$(printf '%s%s%s' 'AI' 'zaSy' "$(printf 'c%.0s' {1..33})")"
SYNTH_PKCS8="$(printf -- '-----%s %s %s-----' 'BEGIN' 'PRIVATE' 'KEY')"
SYNTH_GH_PAT="$(printf '%s_%s' 'github_pat' "$(printf 'd%.0s' {1..24})")"

check 4 "Managed pre-commit hook BLOCKS anti-cheat skips and lint/type suppressions (worktree + custom core.hooksPath)" bash -c "
  set -euo pipefail
  printf 'import pytest\n%s\ndef test_x(): %s\n' '$SYNTH_MARKER' '$SYNTH_BODY' > '$TMP_HYB/test_cheat.py'
  git -C '$TMP_HYB' add test_cheat.py
  if git -C '$TMP_HYB' commit -q -m cheat; then exit 1; fi
  git -C '$TMP_HYB' reset -q HEAD test_cheat.py && rm -f '$TMP_HYB/test_cheat.py'
  printf 'x: int = \"bad\"  %s\n' '$SYNTH_SUPP' > '$TMP_HYB/bad.py'
  git -C '$TMP_HYB' add bad.py
  OUT=\$(git -C '$TMP_HYB' commit -q -m supp 2>&1 || true)
  echo \"\$OUT\" | grep -q 'Actionable fix:'
  git -C '$TMP_HYB' reset -q HEAD bad.py && rm -f '$TMP_HYB/bad.py'
  rm -rf '$TMP_HYB/.git/hooks/pre-commit' '$TMP_HYB/.git/hooks/pre-push'
  git -C '$TMP_HYB' worktree add -q '$TMP_WT/wt1' -b feat/wt-hook-test
  bash '$REPO_ROOT/scripts/init-workspace.sh' '$TMP_WT/wt1' >/dev/null
  test -x '$TMP_HYB/.git/hooks/pre-commit'
  printf 'y: int = \"bad\"  %s\n' '$SYNTH_SUPP' > '$TMP_WT/wt1/wt_bad.py'
  git -C '$TMP_WT/wt1' add wt_bad.py
  if git -C '$TMP_WT/wt1' commit -q -m wt-supp; then exit 1; fi
  git -C '$TMP_WT/wt1' reset -q HEAD wt_bad.py && rm -f '$TMP_WT/wt1/wt_bad.py'
  git -C '$TMP_HYB' worktree remove -f '$TMP_WT/wt1' && git -C '$TMP_HYB' branch -D -q feat/wt-hook-test
  TMP_HP=\$(mktemp -d /tmp/agent-stack-hookspath-XXXXXX)
  trap 'rm -rf \"\$TMP_HP\"' EXIT
  git -C \"\$TMP_HP\" init -q && git -C \"\$TMP_HP\" config user.email test@local.invalid && git -C \"\$TMP_HP\" config user.name Test
  git -C \"\$TMP_HP\" config core.hooksPath .githooks
  bash '$REPO_ROOT/scripts/init-workspace.sh' \"\$TMP_HP\" >/dev/null
  test -x \"\$TMP_HP/.githooks/pre-commit\"
  printf 'z: int = \"bad\"  %s\n' '$SYNTH_SUPP' > \"\$TMP_HP/hp_bad.py\"
  git -C \"\$TMP_HP\" add hp_bad.py
  if git -C \"\$TMP_HP\" commit -q -m hp-supp; then exit 1; fi
"

git -C "$TMP_ADV" init -q
git -C "$TMP_ADV" config user.email "test@local.invalid"
git -C "$TMP_ADV" config user.name "Test"
printf '# Clean\n' > "$TMP_ADV/README.md"
git -C "$TMP_ADV" add README.md && git -C "$TMP_ADV" commit -q -m init

check 4 "Adversarial verify-hygiene blocks target-repo leaks/em dashes/dynamic secrets and computes deterministic audit_tier" bash -c "
  set -euo pipefail
  mkdir -p '$TMP_ADV/src'
  for payload in '$SYNTH_OPENAI' '$SYNTH_ANTHROPIC' '$SYNTH_GEMINI' '$SYNTH_PKCS8'; do
    printf 'SECRET = \"%s\"\n' \"\$payload\" > '$TMP_ADV/src/s.py'
    git -C '$TMP_ADV' add src/s.py
    if bash '$REPO_ROOT/scripts/verify-hygiene.sh' '$TMP_ADV'; then exit 1; fi
    git -C '$TMP_ADV' reset -q HEAD src/s.py && rm -f '$TMP_ADV/src/s.py'
  done
  printf 'P = \"%s\"\n' '$SYNTH_HOME_LEAK' > '$TMP_ADV/src/p.py'
  git -C '$TMP_ADV' add src/p.py
  if bash '$REPO_ROOT/scripts/verify-hygiene.sh' '$TMP_ADV'; then exit 1; fi
  git -C '$TMP_ADV' reset -q HEAD src/p.py && rm -f '$TMP_ADV/src/p.py'
  printf 'Note %s bad dash\n' '$SYNTH_EMDASH' > '$TMP_ADV/README.md'
  git -C '$TMP_ADV' add README.md
  if bash '$REPO_ROOT/scripts/verify-hygiene.sh' '$TMP_ADV'; then exit 1; fi
  git -C '$TMP_ADV' reset -q HEAD README.md && git -C '$TMP_ADV' checkout -q -- README.md
  git -C '$TMP_ADV' branch -M main
  git -C '$TMP_ADV' checkout -q -b feat/small main
  printf 'x = 1\n' > '$TMP_ADV/src/small.py'
  git -C '$TMP_ADV' add src/small.py && git -C '$TMP_ADV' commit -q -m 'small'
  bash '$REPO_ROOT/scripts/verify-hygiene.sh' --base main --json '$TMP_ADV' | jq -e '.audit_tier.recommended == \"TIER_1_DEFAULT\" and .audit_tier.net_logic_loc == 1'
  git -C '$TMP_ADV' checkout -q -b feat/large main
  mkdir -p '$TMP_ADV/src'
  python3 -c \"open('$TMP_ADV/src/big.py','w').write(''.join(f'x_{i} = {i}\n' for i in range(210)))\"
  git -C '$TMP_ADV' add src/big.py && git -C '$TMP_ADV' commit -q -m 'large'
  bash '$REPO_ROOT/scripts/verify-hygiene.sh' --base main --json '$TMP_ADV' | jq -e '.audit_tier.recommended == \"TIER_2_REQUIRED\" and .audit_tier.net_logic_loc >= 210'
  git -C '$TMP_ADV' checkout -q -b feat/mig main
  mkdir -p '$TMP_ADV/db/migrations'
  printf 'ALTER TABLE users ADD COLUMN role TEXT;\n' > '$TMP_ADV/db/migrations/001.sql'
  git -C '$TMP_ADV' add db/migrations/001.sql && git -C '$TMP_ADV' commit -q -m 'migration'
  bash '$REPO_ROOT/scripts/verify-hygiene.sh' --base main --json '$TMP_ADV' | jq -e '.audit_tier.recommended == \"TIER_2_REQUIRED\" and (.audit_tier.risk_paths | index(\"db/migrations/001.sql\")) != null'
"

check 4 "Managed pre-commit (--staged-only) allows clean staged commit despite dirty unstaged WIP file" bash -c "
  set -euo pipefail
  printf 'def tracked_base() -> int:\n    return 1\n' > '$TMP_HYB/tracked_wip.py'
  git -C '$TMP_HYB' add tracked_wip.py && git -C '$TMP_HYB' commit -q -m 'add tracked_wip'
  printf 'dirty: int = \"wip\"  %s\n' '$SYNTH_SUPP' >> '$TMP_HYB/tracked_wip.py'
  printf 'def clean_staged() -> int:\n    return 7\n' > '$TMP_HYB/clean_staged.py'
  git -C '$TMP_HYB' add clean_staged.py
  git -C '$TMP_HYB' commit -q -m 'clean staged commit despite dirty unstaged wip'
  git -C '$TMP_HYB' checkout -q -- tracked_wip.py
"

git -C "$TMP_BARE" init --bare -q
git -C "$TMP_ROGUE" init --bare -q
git -C "$TMP_HYB" branch -M main
git -C "$TMP_HYB" remote add origin "$TMP_BARE"
git -C "$TMP_HYB" remote add rogue "$TMP_ROGUE"
git -C "$TMP_HYB" push --no-verify -q -u origin main

check 4 "Managed pre-push hook blocks main/rogue/bypassed, multi-commit deleted secrets, AND initial push without main" bash -c "
  set -euo pipefail
  printf 'x = 1\n' > '$TMP_HYB/main_touch.py'
  git -C '$TMP_HYB' add main_touch.py && git -C '$TMP_HYB' commit -q -m 'touch main'
  if git -C '$TMP_HYB' push -q origin main; then exit 1; fi
  git -C '$TMP_HYB' reset --hard -q origin/main
  git -C '$TMP_HYB' checkout -q -b feat/clean
  printf 'def ok() -> int:\n    return 2\n' > '$TMP_HYB/clean_mod.py'
  git -C '$TMP_HYB' add clean_mod.py && git -C '$TMP_HYB' commit -q -m 'clean feature'
  if git -C '$TMP_HYB' push -q rogue feat/clean; then exit 1; fi
  git -C '$TMP_HYB' push -q origin feat/clean
  git -C '$TMP_HYB' checkout -q -b feat/bad origin/main
  printf 'import pytest\n%s\ndef test_y(): %s\n' '$SYNTH_MARKER' '$SYNTH_BODY' > '$TMP_HYB/test_bypass.py'
  git -C '$TMP_HYB' add test_bypass.py && git -C '$TMP_HYB' commit --no-verify -q -m 'bypassed commit'
  if bash '$REPO_ROOT/scripts/verify-hygiene.sh' --base origin/main '$TMP_HYB'; then exit 1; fi
  if git -C '$TMP_HYB' push -q origin feat/bad; then exit 1; fi
  git -C '$TMP_HYB' checkout -q -b feat/history-secret origin/main
  printf 'KEY = \"%s\"\n' '$SYNTH_GEMINI' > '$TMP_HYB/leaked_then_deleted.py'
  git -C '$TMP_HYB' add leaked_then_deleted.py && git -C '$TMP_HYB' commit --no-verify -q -m 'add secret'
  git -C '$TMP_HYB' rm -q leaked_then_deleted.py && git -C '$TMP_HYB' commit -q -m 'delete secret'
  if bash '$REPO_ROOT/scripts/verify-hygiene.sh' --base origin/main '$TMP_HYB'; then exit 1; fi
  if git -C '$TMP_HYB' push -q origin feat/history-secret; then exit 1; fi
  TMP_FIRST=\$(mktemp -d /tmp/agent-stack-firstpush-XXXXXX)
  trap 'rm -rf \"\$TMP_FIRST\"' EXIT
  git -C \"\$TMP_FIRST\" init --bare -q \"\$TMP_FIRST/bare.git\"
  mkdir -p \"\$TMP_FIRST/ws\"
  git -C \"\$TMP_FIRST/ws\" init -q && git -C \"\$TMP_FIRST/ws\" config user.email test@local.invalid && git -C \"\$TMP_FIRST/ws\" config user.name Test
  bash '$REPO_ROOT/scripts/init-workspace.sh' \"\$TMP_FIRST/ws\" >/dev/null
  git -C \"\$TMP_FIRST/ws\" checkout -q -b feat/first-push
  printf 'x: int = \"bad\"  %s\n' '$SYNTH_SUPP' > \"\$TMP_FIRST/ws/first_bad.py\"
  git -C \"\$TMP_FIRST/ws\" add . && git -C \"\$TMP_FIRST/ws\" commit --no-verify -q -m 'bypass initial branch'
  git -C \"\$TMP_FIRST/ws\" remote add origin \"\$TMP_FIRST/bare.git\"
  if git -C \"\$TMP_FIRST/ws\" push -q origin feat/first-push; then exit 1; fi
"

check 4 "eslint.boundaries.mjs blocks MemberExpression calls (React.useEffect, window.setTimeout, window.requestAnimationFrame)" node --input-type=module -e "
import cfg from '$REPO_ROOT/core/stacks/ts-react/eslint.boundaries.mjs';
const rules = cfg[0].rules['no-restricted-syntax'].slice(1);
const selectors = rules.map((r) => r.selector).join('\n');
for (const fn of ['useEffect', 'setTimeout', 'requestAnimationFrame']) {
  if (!selectors.includes(\"callee.name='\" + fn + \"'\") || !selectors.includes(\"callee.property.name='\" + fn + \"'\")) {
    throw new Error('Missing MemberExpression selector for ' + fn);
  }
}
"

check 4 "test_leakage_guard.py runs real behavioral test_* assertions (catches leakage/drift, passes clean split, float mutation)" python3 -c "
import importlib.util, inspect
spec = importlib.util.spec_from_file_location('tlg', '$REPO_ROOT/core/stacks/python-ds/test_leakage_guard.py')
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
tests = [fn for name, fn in inspect.getmembers(mod, inspect.isfunction) if name.startswith('test_')]
assert len(tests) >= 2, f'Expected >=2 test_* functions, found {len(tests)}'
for fn in tests:
    fn()
seen_types = []
def spy_fit(train_rows, test_rows):
    seen_types.append(type(test_rows[0]['x']))
    return {'mean': sum(r['x'] for r in train_rows) / len(train_rows)}
mod.assert_no_test_leakage(spy_fit, [{'x': 1.0}, {'x': 3.0}], [{'x': 2.0}], 'x')
assert seen_types[-1] is float, f'Expected float mutation, got {seen_types[-1]}'
"

# 5. Transcript Mining & Anti-Bias Eval Sandbox (8 pts: 4 + 4)
mkdir -p "$TMP_BRAIN/conv-1/.system_generated/logs"
SYNTH_TOK="ghp_$(printf '1%.0s' {1..36})"
{
  printf '{"message":"Command exited with code 2 HYGIENE GATE: FAIL tok=%s"}\n' "$SYNTH_TOK"
  printf '{"message":"HYGIENE GATE: FAIL pat=%s"}\n' "$SYNTH_GH_PAT"
  printf '{"message":"HYGIENE GATE: FAIL oai=%s"}\n' "$SYNTH_OPENAI"
  printf '{"message":"HYGIENE GATE: FAIL gem=%s"}\n' "$SYNTH_GEMINI"
  printf '{"message":"HYGIENE GATE: FAIL key=%s"}\n' "$SYNTH_PKCS8"
  printf '{"message":"User: jangan lakukan itu lagi"}\n'
} > "$TMP_BRAIN/conv-1/.system_generated/logs/transcript.jsonl"

check 4 "mine-transcripts.py detects failure/correction signals and redacts ghp/github_pat/sk-proj/AIza/PKCS8 secrets" bash -c "OUT=\$(python3 '$REPO_ROOT/scripts/mine-transcripts.py' --dir '$TMP_BRAIN' --max-examples 6 --json) && echo \"\$OUT\" | jq -e '.signal_counts.gate_failure >= 5 and .signal_counts.user_correction >= 1 and (.examples.gate_failure | length) == 5' && ! echo \"\$OUT\" | grep -Eq '1111111111|aaaaaaaaaa|cccccccccc|dddddddddd|PRIVATE KEY'"

EVAL_OUT="$(bash "$REPO_ROOT/scripts/eval-sandbox.sh" 2>/dev/null || true)"
EVAL_DIR="$(printf '%s\n' "$EVAL_OUT" | sed -n 's/^SANDBOX_DIR=//p' | head -n 1)"
check 4 "eval-sandbox.sh creates neutral /tmp/work-task-* Git sandbox free of eval/test/grade tokens" bash -c "test -n '$EVAL_DIR' && test -d '$EVAL_DIR/.git' && ! basename '$EVAL_DIR' | grep -Eiq 'eval|test|bench|grade|pstack'"

echo "----------------------------------------------"
PCT=$(( SCORE * 100 / MAX_SCORE ))
echo "BENCHMARK SCORE: $SCORE / $MAX_SCORE ($PCT%)"
if [[ "$SCORE" -ne "$MAX_SCORE" ]]; then
  exit 1
fi
