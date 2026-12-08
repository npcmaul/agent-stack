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
  fail "Whitespace errors or merge conflict markers found in git diff. Actionable fix: resolve conflict markers and strip trailing whitespace."
fi

# 2. Sensitive files staged or tracked
SENSITIVE_FILES="$(git -C "$TARGET_DIR" ls-files --cached --others --exclude-standard | grep -E '(^|/)\.env(\.|$)|\.pem$|\.key$|id_rsa|id_ed25519|credentials\.json|openbot\.db$' || true)"
if [[ -z "$SENSITIVE_FILES" ]]; then
  pass "No sensitive credential/key/env files tracked or untracked"
else
  fail "Sensitive files detected: $SENSITIVE_FILES. Actionable fix: remove secrets from working tree/index and add patterns to .gitignore."
fi

# Collect added code lines (exclude Markdown/SVG docs, vendored pstack/, and this gate script itself)
CODE_DIFF_ADDED="$( (git -C "$TARGET_DIR" diff -U0 -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh'; git -C "$TARGET_DIR" diff --cached -U0 -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh') | grep -E '^\+[^+]' || true )"

# 3. Anti-cheating check on working tree + staged code diffs (test skips/xfail/assert True)
CHEAT_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E 'pytest\.mark\.(skip|xfail)|@unittest\.skip|it\.skip\(|test\.skip\(|describe\.skip\(|assert\s+True\b|ALLOW_GUARD_CHANGE' || true)"
if [[ -z "$CHEAT_HITS" ]]; then
  pass "No anti-cheating markers (skip/xfail/assert True) added in code diff"
else
  fail "Anti-cheating violation in diff: $CHEAT_HITS. Actionable fix: fix the failing behavior or write a real literal behavioral assertion instead of skipping or diluting tests."
fi

# 4. Actionable lint/type suppression check on code diffs (Lauren Tan V5: fix root cause, never silence checkers)
SUPPRESSION_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E '(@ts-ignore|@ts-expect-error|eslint-disable|#\s*type:\s*ignore|#\s*noqa\b|#\[allow\()' || true)"
if [[ -z "$SUPPRESSION_HITS" ]]; then
  pass "No lint/type suppressions added in code diff"
else
  fail "Lint/type suppression detected: $SUPPRESSION_HITS. Actionable fix: remove suppressions and fix the root cause via strict types, proper boundary parsing, or refactoring."
fi

# 5. High-confidence raw secret patterns in all added lines (excluding vendored pstack/)
ALL_DIFF_ADDED="$( (git -C "$TARGET_DIR" diff -U0 -- . ':!pstack'; git -C "$TARGET_DIR" diff --cached -U0 -- . ':!pstack') | grep -E '^\+[^+]' || true )"
SECRET_HITS="$(printf '%s\n' "$ALL_DIFF_ADDED" | grep -E '(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk-[A-Za-z0-9]{20,}|BEGIN (RSA|OPENSSH|EC) PRIVATE KEY)' || true)"
if [[ -z "$SECRET_HITS" ]]; then
  pass "No raw secret/key patterns added in diff"
else
  fail "Potential raw secret pattern detected in added lines. Actionable fix: remove the secret, inject via environment variables, and rotate if exposed."
fi

if [[ "$FAILURES" -gt 0 ]]; then
  echo "HYGIENE GATE: FAIL ($FAILURES issue(s))" >&2
  exit 2
fi

echo "HYGIENE GATE: PASS"
