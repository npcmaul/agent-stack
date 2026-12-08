#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-$(pwd)}"
FAILURES=0

fail() {
  echo "[FAIL] $1" >&2
  FAILURES=$((FAILURES + 1))
}

pass() {
  echo "[PASS] $1"
}

if ! git -C "$TARGET_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[INFO] Not a Git repository: $TARGET_DIR (skipping git diff checks)"
  exit 0
fi

# 1. Whitespace and conflict markers (exclude vendored unmodified pstack/ if present)
if git -C "$TARGET_DIR" diff --check -- . ':!pstack' >/dev/null 2>&1 && git -C "$TARGET_DIR" diff --cached --check -- . ':!pstack' >/dev/null 2>&1; then
  pass "No whitespace errors or merge conflict markers"
else
  fail "Whitespace errors or merge conflict markers found in git diff"
fi

# 2. Sensitive files staged or tracked
SENSITIVE_FILES="$(git -C "$TARGET_DIR" ls-files --cached --others --exclude-standard | grep -E '(^|/)\.env(\.|$)|\.pem$|\.key$|id_rsa|id_ed25519|credentials\.json|openbot\.db$' || true)"
if [[ -z "$SENSITIVE_FILES" ]]; then
  pass "No sensitive credential/key/env files tracked or untracked"
else
  fail "Sensitive files detected: $SENSITIVE_FILES"
fi

# 3. Anti-cheating check on working tree + staged code diffs (exclude Markdown/SVG docs and vendored pstack/)
CODE_DIFF_ADDED="$( (git -C "$TARGET_DIR" diff -U0 -- . ':!*.md' ':!*.svg' ':!pstack'; git -C "$TARGET_DIR" diff --cached -U0 -- . ':!*.md' ':!*.svg' ':!pstack') | grep -E '^\+[^+]' || true )"
CHEAT_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E 'pytest\.mark\.(skip|xfail)|@unittest\.skip|it\.skip\(|test\.skip\(|describe\.skip\(|assert\s+True\b|ALLOW_GUARD_CHANGE' || true)"
if [[ -z "$CHEAT_HITS" ]]; then
  pass "No anti-cheating markers (skip/xfail/assert True) added in code diff"
else
  fail "Anti-cheating violation in diff: $CHEAT_HITS"
fi

# 4. High-confidence raw secret patterns in all added lines (excluding vendored pstack/)
ALL_DIFF_ADDED="$( (git -C "$TARGET_DIR" diff -U0 -- . ':!pstack'; git -C "$TARGET_DIR" diff --cached -U0 -- . ':!pstack') | grep -E '^\+[^+]' || true )"
SECRET_HITS="$(printf '%s\n' "$ALL_DIFF_ADDED" | grep -E '(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk-[A-Za-z0-9]{20,}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY)' || true)"
if [[ -z "$SECRET_HITS" ]]; then
  pass "No raw secret/key patterns added in diff"
else
  fail "Potential raw secret pattern detected in added lines"
fi

if [[ "$FAILURES" -gt 0 ]]; then
  echo "HYGIENE GATE: FAIL ($FAILURES issue(s))" >&2
  exit 2
fi

echo "HYGIENE GATE: PASS"
