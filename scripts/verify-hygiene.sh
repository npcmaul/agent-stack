#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/verify-hygiene.sh [OPTIONS] [target-dir]

Runs 6 deterministic pre-handoff hygiene checks on a Git repository:
  1. Whitespace and merge conflict markers (excluding vendored pstack/)
  2. Sensitive credential/key/env/session-DB files tracked or untracked
  3. Anti-cheating markers (skip/xfail/assert True) added in code diffs
  4. Lint/type suppressions (@ts-ignore, eslint-disable, # type: ignore, # noqa) in code diffs
  5. High-confidence raw secret patterns in all added lines
  6. Docs, privacy & skill-size hygiene (zero personal /home/<user> leaks, zero em/en dashes
     in active Markdown docs, and authored core/skills/*/*/SKILL.md <= 250 lines)

Options:
  --base <ref>    Also scan committed branch diff (<ref>...HEAD or <ref>...<head>) and per-commit secret history.
  --head <ref>    Head commit/ref to compare against --base (default: HEAD).
  --staged-only   Scan staged index only (used by pre-commit so unstaged WIP does not block clean commits).
  --json          Emit machine-readable JSON verdict to stdout.
  -h, --help      Show this help message and exit.

Exit codes:
  0  HYGIENE GATE: PASS (or non-Git directory skipped)
  2  HYGIENE GATE: FAIL (one or more violations detected)
EOF
}

JSON_MODE=0
STAGED_ONLY=0
BASE_REF=""
HEAD_REF=""
TARGET_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --base)
      if [[ $# -lt 2 ]]; then
        echo "Error: --base requires a git ref (e.g. origin/main). Actionable fix: pass '--base origin/main'." >&2
        exit 1
      fi
      BASE_REF="$2"
      shift 2
      ;;
    --head)
      if [[ $# -lt 2 ]]; then
        echo "Error: --head requires a git ref or SHA. Actionable fix: pass '--head HEAD' or a commit SHA." >&2
        exit 1
      fi
      HEAD_REF="$2"
      shift 2
      ;;
    --staged-only)
      STAGED_ONLY=1
      shift
      ;;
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

AUDIT_TIER_JSON=""

emit_json() {
  local verdict="$1"
  python3 - "$TARGET_DIR" "$verdict" "$FAILURES" "$AUDIT_TIER_JSON" "${#CHECK_NAMES[@]}" "${CHECK_NAMES[@]}" "${CHECK_STATUSES[@]}" "${CHECK_MESSAGES[@]}" <<'PY'
import json
import sys

target = sys.argv[1]
verdict = sys.argv[2]
failures = int(sys.argv[3])
audit_tier_raw = sys.argv[4]
n = int(sys.argv[5])
names = sys.argv[6 : 6 + n]
statuses = sys.argv[6 + n : 6 + 2 * n]
messages = sys.argv[6 + 2 * n : 6 + 3 * n]

payload = {
    "target": target,
    "verdict": verdict,
    "failures": failures,
    "checks": [
        {"name": name, "status": status, "message": msg}
        for name, status, msg in zip(names, statuses, messages)
    ],
}
if audit_tier_raw:
    payload["audit_tier"] = json.loads(audit_tier_raw)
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

DIFF_ARGS=()
LOG_RANGE=""
EMPTY_TREE="4b825dc642cb6eb9a060e54bf8d69288fbee4904"
if [[ -n "$BASE_REF" ]]; then
  HEAD_REF="${HEAD_REF:-HEAD}"
  if ! git -C "$TARGET_DIR" rev-parse --verify "${BASE_REF}^{commit}" >/dev/null 2>&1; then
    echo "Error: invalid --base ref '$BASE_REF'. Actionable fix: pass an existing commit/branch ref (e.g. origin/main)." >&2
    exit 1
  fi
  if ! git -C "$TARGET_DIR" rev-parse --verify "${HEAD_REF}^{commit}" >/dev/null 2>&1; then
    echo "Error: invalid --head ref '$HEAD_REF'. Actionable fix: pass an existing commit/branch ref or SHA." >&2
    exit 1
  fi
  if git -C "$TARGET_DIR" merge-base "$BASE_REF" "$HEAD_REF" >/dev/null 2>&1; then
    DIFF_ARGS=("${BASE_REF}...${HEAD_REF}")
  else
    DIFF_ARGS=("${BASE_REF}..${HEAD_REF}")
  fi
  LOG_RANGE="${BASE_REF}..${HEAD_REF}"
elif [[ -n "$HEAD_REF" ]]; then
  if ! git -C "$TARGET_DIR" rev-parse --verify "${HEAD_REF}^{commit}" >/dev/null 2>&1; then
    echo "Error: invalid --head ref '$HEAD_REF'. Actionable fix: pass an existing commit/branch ref or SHA." >&2
    exit 1
  fi
  DIFF_ARGS=("$EMPTY_TREE" "$HEAD_REF")
  LOG_RANGE="$HEAD_REF"
fi

# 1. Whitespace and conflict markers (exclude vendored unmodified pstack/ if present)
WS_OK=1
if [[ "$STAGED_ONLY" -eq 1 ]]; then
  if ! git -C "$TARGET_DIR" diff --cached --check -- . ':!pstack' >/dev/null 2>&1; then
    WS_OK=0
  fi
else
  if ! git -C "$TARGET_DIR" diff --check -- . ':!pstack' >/dev/null 2>&1 \
    || ! git -C "$TARGET_DIR" diff --cached --check -- . ':!pstack' >/dev/null 2>&1; then
    WS_OK=0
  fi
fi
if [[ "${#DIFF_ARGS[@]}" -gt 0 ]] && ! git -C "$TARGET_DIR" diff --check "${DIFF_ARGS[@]}" -- . ':!pstack' >/dev/null 2>&1; then
  WS_OK=0
fi
if [[ "$WS_OK" -eq 1 ]]; then
  record_check "whitespace_conflicts" "PASS" "No whitespace errors or merge conflict markers"
else
  record_check "whitespace_conflicts" "FAIL" "Whitespace errors or merge conflict markers found in git diff. Actionable fix: resolve conflict markers and strip trailing whitespace."
fi

# 2. Sensitive files staged, tracked, untracked, or added in branch range
SENSITIVE_FILES="$( (
  if [[ "$STAGED_ONLY" -eq 1 ]]; then
    git -C "$TARGET_DIR" diff --cached --name-only --diff-filter=AM
  else
    git -C "$TARGET_DIR" ls-files --cached --others --exclude-standard
  fi
  if [[ "${#DIFF_ARGS[@]}" -gt 0 ]]; then
    git -C "$TARGET_DIR" diff --name-only --diff-filter=AM "${DIFF_ARGS[@]}"
  fi
) | sort -u | grep -E '(^|/)\.env(\.|$)|\.pem$|\.key$|id_rsa|id_ed25519|credentials\.json|openbot\.db$|auth\.json$' | grep -vE '(^|/)\.env\.(example|sample|template)$' || true)"
if [[ -z "$SENSITIVE_FILES" ]]; then
  record_check "sensitive_files" "PASS" "No sensitive credential/key/env files tracked or untracked"
else
  record_check "sensitive_files" "FAIL" "Sensitive files detected: $SENSITIVE_FILES. Actionable fix: remove secrets from working tree/index and add patterns to .gitignore."
fi

# Collect added code lines (exclude Markdown/SVG docs, vendored pstack/, and this gate script itself)
CODE_DIFF_ADDED="$( (
  if [[ "$STAGED_ONLY" -eq 0 ]]; then
    git -C "$TARGET_DIR" diff -U0 -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh'
  fi
  git -C "$TARGET_DIR" diff --cached -U0 -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh'
  if [[ "${#DIFF_ARGS[@]}" -gt 0 ]]; then
    git -C "$TARGET_DIR" diff -U0 "${DIFF_ARGS[@]}" -- . ':!*.md' ':!*.svg' ':!pstack' ':!scripts/verify-hygiene.sh'
  fi
) | grep -E '^\+[^+]' || true )"

# 3. Anti-cheating check on working tree + staged + branch code diffs
CHEAT_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E 'pytest\.mark\.(skip|xfail)|@unittest\.skip|it\.skip\(|test\.skip\(|describe\.skip\(|assert\s+True\b|ALLOW_GUARD_CHANGE' || true)"
if [[ -z "$CHEAT_HITS" ]]; then
  record_check "anti_cheating" "PASS" "No anti-cheating markers (skip/xfail/assert True) added in code diff"
else
  record_check "anti_cheating" "FAIL" "Anti-cheating violation in diff: $CHEAT_HITS. Actionable fix: fix the failing behavior or write a real literal behavioral assertion instead of skipping or diluting tests."
fi

# 4. Actionable lint/type suppression check on code diffs
SUPPRESSION_HITS="$(printf '%s\n' "$CODE_DIFF_ADDED" | grep -E '(@ts-ignore|@ts-expect-error|eslint-disable|#\s*type:\s*ignore|#\s*noqa\b|#\[allow\()' || true)"
if [[ -z "$SUPPRESSION_HITS" ]]; then
  record_check "lint_suppressions" "PASS" "No lint/type suppressions added in code diff"
else
  record_check "lint_suppressions" "FAIL" "Lint/type suppression detected: $SUPPRESSION_HITS. Actionable fix: remove suppressions and fix the root cause via strict types, proper boundary parsing, or refactoring."
fi

# 5. High-confidence raw secret patterns in added lines + per-commit history on --base/--head (excluding vendored pstack/)
ALL_DIFF_ADDED="$( (
  if [[ "$STAGED_ONLY" -eq 0 ]]; then
    git -C "$TARGET_DIR" diff -U0 -- . ':!pstack'
  fi
  git -C "$TARGET_DIR" diff --cached -U0 -- . ':!pstack'
  if [[ "${#DIFF_ARGS[@]}" -gt 0 ]]; then
    git -C "$TARGET_DIR" diff -U0 "${DIFF_ARGS[@]}" -- . ':!pstack'
    git -C "$TARGET_DIR" log -p -U0 "$LOG_RANGE" -- . ':!pstack'
  fi
) | grep -E '^\+[^+]' || true )"
SECRET_HITS="$(printf '%s\n' "$ALL_DIFF_ADDED" | grep -E '(^|[^A-Za-z0-9_])(AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{20,}|sk-(proj-|ant-api[0-9]*-)[A-Za-z0-9_-]{20,}|sk-[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{35}|BEGIN ((RSA|OPENSSH|EC|DSA|ENCRYPTED) )?PRIVATE KEY)' || true)"
if [[ -z "$SECRET_HITS" ]]; then
  record_check "raw_secrets" "PASS" "No raw secret/key patterns added in diff or branch commit history"
else
  record_check "raw_secrets" "FAIL" "Potential raw secret pattern detected in added lines or branch history. Actionable fix: remove the secret, rewrite leaked history before push, inject via environment variables, and rotate if exposed."
fi

# 6. Privacy, plain-dash & SkillsBench compactness hygiene across all non-vendored repo files
DOC_HYGIENE_ERR="$(python3 - "$TARGET_DIR" "$STAGED_ONLY" <<'PY'
import glob, os, re, subprocess, sys

root = sys.argv[1]
staged_only = sys.argv[2] == "1"
errs = []

skip_prefixes = ("pstack/", "node_modules/", ".venv/", "venv/", "dist/", "build/")
skip_exts = (".pyc", ".png", ".svg", ".jpg", ".jpeg", ".webp", ".gif", ".ico", ".pdf", ".woff", ".woff2", ".db", ".sqlite")
home_re = re.compile(r"(^|[^a-zA-Z0-9_.-])/home/(?!<user>)[a-zA-Z0-9_-]+")

if staged_only:
    cmd = ["git", "-C", root, "diff", "--cached", "--name-only", "--diff-filter=AM"]
else:
    cmd = ["git", "-C", root, "ls-files", "--cached", "--others", "--exclude-standard"]

try:
    rel_files = sorted(set(subprocess.check_output(cmd, text=True).splitlines()))
except subprocess.CalledProcessError:
    rel_files = []

for rel in rel_files:
    if not rel or rel == "scripts/verify-hygiene.sh":
        continue
    if rel.startswith(skip_prefixes) or rel.endswith(skip_exts):
        continue
    if staged_only:
        try:
            txt = subprocess.check_output(["git", "-C", root, "show", f":{rel}"], stderr=subprocess.DEVNULL).decode("utf-8", errors="ignore")
        except subprocess.CalledProcessError:
            continue
    else:
        fp = os.path.join(root, rel)
        if not os.path.isfile(fp):
            continue
        try:
            txt = open(fp, encoding="utf-8", errors="ignore").read()
        except OSError:
            continue
    if home_re.search(txt):
        errs.append(f"personal home path in {rel}")
    if rel.endswith(".md") and ("\u2014" in txt or "\u2013" in txt):
        errs.append(f"non-plain dash in {rel}")
    if staged_only and re.match(r"^core/skills/[^/]+/[^/]+/SKILL\.md$", rel):
        lines = len(txt.splitlines())
        if lines > 250:
            errs.append(f"{rel} exceeds 250 lines ({lines})")

if not staged_only:
    for sp in glob.glob(os.path.join(root, "core", "skills", "*", "*", "SKILL.md")):
        lines = len(open(sp, encoding="utf-8").readlines())
        if lines > 250:
            errs.append(f"{os.path.relpath(sp, root)} exceeds 250 lines ({lines})")

if errs:
    print("; ".join(errs[:6]))
PY
)"
if [[ -z "$DOC_HYGIENE_ERR" ]]; then
  record_check "docs_skills_hygiene" "PASS" "Zero personal path leaks, zero em/en dashes across repo, and all authored SKILL.md <= 250 lines"
else
  record_check "docs_skills_hygiene" "FAIL" "Docs/skill hygiene violation: $DOC_HYGIENE_ERR. Actionable fix: replace personal paths with ~ or \$HOME, use plain dashes '-', and keep authored SKILL.md <= 250 lines."
fi

if [[ "${#DIFF_ARGS[@]}" -gt 0 ]]; then
  AUDIT_TIER_JSON="$(python3 - "$TARGET_DIR" "${DIFF_ARGS[@]}" <<'PY'
import json, re, subprocess, sys

root = sys.argv[1]
diff_args = sys.argv[2:]
out = subprocess.check_output(
    ["git", "-C", root, "diff", "--numstat", *diff_args, "--", ".", ":!pstack"],
    text=True,
)
skip_exts = (".md", ".svg", ".lock")
skip_names = {"package-lock.json", "pnpm-lock.yaml", "uv.lock", "yarn.lock"}
risk_re = re.compile(
    r"(^|/)(auth|security|migration|migrations|schema|schemas|billing|payment|payments|rbac|acl)(/|[._-])|\.sql$|^\.github/workflows/",
    re.I,
)
net_logic_loc = 0
risk_paths = []
for line in out.splitlines():
    parts = line.split("\t")
    if len(parts) < 3:
        continue
    added, deleted, path = parts[0], parts[1], parts[2]
    if risk_re.search(path):
        risk_paths.append(path)
    base = path.rsplit("/", 1)[-1]
    if path.endswith(skip_exts) or base in skip_names:
        continue
    if added.isdigit() and deleted.isdigit():
        net_logic_loc += int(added) + int(deleted)

recommended = "TIER_2_REQUIRED" if (net_logic_loc > 200 or risk_paths) else "TIER_1_DEFAULT"
print(json.dumps({"recommended": recommended, "net_logic_loc": net_logic_loc, "risk_paths": sorted(set(risk_paths))}))
PY
)"
  if [[ "$JSON_MODE" -eq 0 ]]; then
    TIER_SUMMARY="$(python3 - "$AUDIT_TIER_JSON" <<'PY'
import json, sys
d = json.loads(sys.argv[1])
rp = ",".join(d["risk_paths"]) or "none"
print(f"{d['recommended']} (net_logic_loc={d['net_logic_loc']}, risk_paths={rp})")
PY
)"
    echo "[INFO] AUDIT_TIER: $TIER_SUMMARY"
  fi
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
