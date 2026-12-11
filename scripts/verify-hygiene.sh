#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/verify-hygiene.sh [OPTIONS] [target-dir]

Runs 5 deterministic pre-handoff hygiene checks on a Git repository:
  1. Whitespace and merge conflict markers (excluding vendored pstack/)
  2. Sensitive credential/key/env/session-DB files tracked or untracked
  3. Anti-cheating markers (skip/xfail/assert True) added in code diffs
  4. Lint/type suppressions (@ts-ignore, eslint-disable, # type: ignore, # noqa) in code diffs
  5. High-confidence raw secret patterns in all added lines

Options:
  --json      Emit machine-readable JSON verdict to stdout.
  -h, --help  Show this help message and exit.

Exit codes:
  0  HYGIENE GATE: PASS (or non-Git directory skipped)
  2  HYGIENE GATE: FAIL (one or more violations detected)
EOF
}

JSON_MODE=0
TARGET_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --json)
      JSON_MODE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    -*)
      echo "Error: unknown option '$1'. Actionable fix: run 'bash scripts/verify-hygiene.sh --help' for valid options." >&2
      exit 1
      ;;
    *)
      if [[ -z "$TARGET_DIR" ]]; then
        TARGET_DIR="$1"
        shift
      else
        echo "Error: unexpected positional argument '$1'. Actionable fix: pass at most one [target-dir]." >&2
        exit 1
      fi
      ;;
  esac
done

TARGET_DIR="${TARGET_DIR:-$(pwd)}"
FAILURES=0
CHECK_NAMES=()
CHECK_STATUSES=()
CHECK_MESSAGES=()

record_check() {
  local name="$1"
  local status="$2"
  local msg="$3"
  CHECK_NAMES+=("$name")
  CHECK_STATUSES+=("$status")
  CHECK_MESSAGES+=("$msg")
  if [[ "$status" == "FAIL" ]]; then
    FAILURES=$((FAILURES + 1))
    if [[ "$JSON_MODE" -eq 0 ]]; then
      echo "[FAIL] $msg" >&2
    fi
  else
    if [[ "$JSON_MODE" -eq 0 ]]; then
      echo "[PASS] $msg"
    fi
  fi
}

emit_json() {
  local verdict="$1"
  python3 - "$TARGET_DIR" "$verdict" "$FAILURES" "${#CHECK_NAMES[@]}" "${CHECK_NAMES[@]}" "${CHECK_STATUSES[@]}" "${CHECK_MESSAGES[@]}" <<'PY'
import json
import sys

target = sys.argv[1]
verdict = sys.argv[2]
failures = int(sys.argv[3])
n = int(sys.argv[4])
names = sys.argv[5 : 5 + n]
statuses = sys.argv[5 + n : 5 + 2 * n]
messages = sys.argv[5 + 2 * n : 5 + 3 * n]

payload = {
    "target": target,
    "verdict": verdict,
    "failures": failures,
    "checks": [
        {"name": name, "status": status, "message": msg}
        for name, status, msg in zip(names, statuses, messages)
    ],
}
print(json.dumps(payload, indent=2))
PY
}

if ! git -C "$TARGET_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if [[ "$JSON_MODE" -eq 1 ]]; then
    emit_json "SKIP"
  else
    echo "[INFO] Not a Git repository: $TARGET_DIR (skipping git diff checks)"
  fi
  exit 0
fi

# 1. Whitespace and conflict markers (exclude vendored unmodified pstack/ if present)
if git -C "$TARGET_DIR" diff --check -- . ':!pstack' >/dev/null 2>&1 && git -C "$TARGET_DIR" diff --cached --check -- . ':!pstack' >/dev/null 2>&1; then
  record_check "whitespace_conflicts" "PASS" "No whitespace errors or merge conflict markers"
else
  record_check "whitespace_conflicts" "FAIL" "Whitespace errors or merge conflict markers found in git diff. Actionable fix: resolve conflict markers and strip trailing whitespace."
fi

# 2. Sensitive files staged or tracked
SENSITIVE_FILES="$(git -C "$TARGET_DIR" ls-files --cached --others --exclude-standard | grep -E '(^|/)\.env(\.|$)|\.pem$|\.key$|id_rsa|id_ed25519|credentials\.json|openbot\.db$' | grep -vE '(^|/)\.env\.(example|sample|template)$' || true)"
if [[ -z "$SENSITIVE_FILES" ]]; then
  record_check "sensitive_files" "PASS" "No sensitive credential/key/env files tracked or untracked"
else
  record_check "sensitive_files" "FAIL" "Sensitive files detected: $SENSITIVE_FILES. Actionable fix: remove secrets from working tree/index and add patterns to .gitignore."
fi

# Collect added code lines (exclude Markdown/SVG docs, vendored pstack/, and this gate script itself)
CODE_DIFF_ADDED="$( (git -C "$TARGET_DIR" diff -U0 -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh'; git -C "$TARGET_DIR" diff --cached -U0 -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh') | grep -E '^\+[^+]' || true )"

# 3. Anti-cheating check on working tree + staged code diffs (test skips/xfail/assert True)
CHEAT_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E 'pytest\.mark\.(skip|xfail)|@unittest\.skip|it\.skip\(|test\.skip\(|describe\.skip\(|assert\s+True\b|ALLOW_GUARD_CHANGE' || true)"
if [[ -z "$CHEAT_HITS" ]]; then
  record_check "anti_cheating" "PASS" "No anti-cheating markers (skip/xfail/assert True) added in code diff"
else
  record_check "anti_cheating" "FAIL" "Anti-cheating violation in diff: $CHEAT_HITS. Actionable fix: fix the failing behavior or write a real literal behavioral assertion instead of skipping or diluting tests."
fi

# 4. Actionable lint/type suppression check on code diffs (Lauren Tan V5: fix root cause, never silence checkers)
SUPPRESSION_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E '(@ts-ignore|@ts-expect-error|eslint-disable|#\s*type:\s*ignore|#\s*noqa\b|#\[allow\()' || true)"
if [[ -z "$SUPPRESSION_HITS" ]]; then
  record_check "lint_suppressions" "PASS" "No lint/type suppressions added in code diff"
else
  record_check "lint_suppressions" "FAIL" "Lint/type suppression detected: $SUPPRESSION_HITS. Actionable fix: remove suppressions and fix the root cause via strict types, proper boundary parsing, or refactoring."
fi

# 5. High-confidence raw secret patterns in all added lines (excluding vendored pstack/)
ALL_DIFF_ADDED="$( (git -C "$TARGET_DIR" diff -U0 -- . ':!pstack'; git -C "$TARGET_DIR" diff --cached -U0 -- . ':!pstack') | grep -E '^\+[^+]' || true )"
SECRET_HITS="$(printf '%s\n' "$ALL_DIFF_ADDED" | grep -E '(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk-[A-Za-z0-9]{20,}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY)' || true)"
if [[ -z "$SECRET_HITS" ]]; then
  record_check "raw_secrets" "PASS" "No raw secret/key patterns added in diff"
else
  record_check "raw_secrets" "FAIL" "Potential raw secret pattern detected in added lines. Actionable fix: remove the secret, inject via environment variables, and rotate if exposed."
fi

if [[ "$FAILURES" -gt 0 ]]; then
  if [[ "$JSON_MODE" -eq 1 ]]; then
    emit_json "FAIL"
  else
    echo "HYGIENE GATE: FAIL ($FAILURES issue(s))" >&2
  fi
  exit 2
fi

if [[ "$JSON_MODE" -eq 1 ]]; then
  emit_json "PASS"
else
  echo "HYGIENE GATE: PASS"
fi
