#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/resource-guard.sh [OPTIONS]

Monitors host RAM, swap, and CPU load against the 90% utilization envelope:
  - < 80% RAM (and < 60% swap): GREEN  -> max_concurrent=2 disjoint jobs
  - 80-89% RAM (and < 60% swap): WARN  -> emits warning banner, throttles max_concurrent=1
  - >= 90% RAM (or >= 60% swap): BLOCKED -> blocks heavy spawns (--check-spawn exits 3)

Options:
  --check-spawn  Exit 3 when status is BLOCKED (>= 90% RAM or >= 60% swap).
  --json         Emit machine-readable JSON telemetry to stdout.
  -h, --help     Show this help message and exit.

Environment overrides (for deterministic testing):
  RESOURCE_GUARD_MEM_PCT_OVERRIDE   Integer 0-100 simulating host RAM usage percentage.
  RESOURCE_GUARD_SWAP_PCT_OVERRIDE  Integer 0-100 simulating swap usage percentage.
EOF
}

CHECK_SPAWN=0
JSON_MODE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --check-spawn)
      CHECK_SPAWN=1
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
    *)
      echo "Error: unknown option '$1'. Actionable fix: run 'bash scripts/resource-guard.sh --help'." >&2
      exit 1
      ;;
  esac
done

RESULT_JSON="$(python3 - <<'PY'
import json
import os
import subprocess

mem = {}
with open("/proc/meminfo", encoding="utf-8") as f:
    for line in f:
        parts = line.split(":")
        if len(parts) == 2:
            val = parts[1].strip().split()[0]
            if val.isdigit():
                mem[parts[0].strip()] = int(val)

mem_total_kb = max(1, mem.get("MemTotal", 1))
mem_avail_kb = mem.get("MemAvailable", mem.get("MemFree", 0))
mem_used_kb = max(0, mem_total_kb - mem_avail_kb)
mem_pct = round(mem_used_kb * 100.0 / mem_total_kb, 1)

swap_total_kb = mem.get("SwapTotal", 0)
swap_free_kb = mem.get("SwapFree", 0)
swap_used_kb = max(0, swap_total_kb - swap_free_kb)
swap_pct = round(swap_used_kb * 100.0 / swap_total_kb, 1) if swap_total_kb > 0 else 0.0

if os.environ.get("RESOURCE_GUARD_MEM_PCT_OVERRIDE"):
    mem_pct = float(os.environ["RESOURCE_GUARD_MEM_PCT_OVERRIDE"])
if os.environ.get("RESOURCE_GUARD_SWAP_PCT_OVERRIDE"):
    swap_pct = float(os.environ["RESOURCE_GUARD_SWAP_PCT_OVERRIDE"])

load1 = 0.0
try:
    load1 = float(open("/proc/loadavg", encoding="utf-8").read().split()[0])
except Exception:
    pass
cpu_threads = os.cpu_count() or 1

if mem_pct >= 90.0 or swap_pct >= 60.0:
    status = "BLOCKED"
    max_concurrent = 0
    action = "Block heavy spawns; close idle browsers/builds or wait for active job to finish."
elif mem_pct >= 80.0:
    status = "WARN"
    max_concurrent = 1
    action = "Throttle new spawns to 1 sequential worker until RAM drops below 80%."
else:
    status = "GREEN"
    max_concurrent = 2
    action = "Up to 2 concurrent disjoint Layer 2 bots or subagents permitted."

top_procs = []
if status == "BLOCKED":
    try:
        out = subprocess.check_output(
            ["ps", "-eo", "pid,rss,comm", "--sort=-rss"],
            text=True,
            stderr=subprocess.DEVNULL,
        ).splitlines()[1:6]
        for row in out:
            cols = row.split(None, 2)
            if len(cols) == 3:
                top_procs.append({"pid": int(cols[0]), "rss_mib": round(int(cols[1]) / 1024.0, 1), "comm": cols[2]})
    except Exception:
        pass

payload = {
    "status": status,
    "max_concurrent": max_concurrent,
    "mem_total_mib": round(mem_total_kb / 1024.0, 1),
    "mem_used_mib": round(mem_used_kb / 1024.0, 1),
    "mem_avail_mib": round(mem_avail_kb / 1024.0, 1),
    "mem_pct": mem_pct,
    "swap_pct": swap_pct,
    "cpu_threads": cpu_threads,
    "load1": load1,
    "warn_threshold_pct": 80,
    "block_threshold_pct": 90,
    "action": action,
    "top_rss": top_procs,
}
print(json.dumps(payload, indent=2))
PY
)"

STATUS="$(printf '%s\n' "$RESULT_JSON" | jq -r '.status')"
MEM_PCT="$(printf '%s\n' "$RESULT_JSON" | jq -r '.mem_pct')"
SWAP_PCT="$(printf '%s\n' "$RESULT_JSON" | jq -r '.swap_pct')"
MAX_CONC="$(printf '%s\n' "$RESULT_JSON" | jq -r '.max_concurrent')"
ACTION="$(printf '%s\n' "$RESULT_JSON" | jq -r '.action')"

if [[ "$JSON_MODE" -eq 1 ]]; then
  printf '%s\n' "$RESULT_JSON"
else
  if [[ "$STATUS" == "GREEN" ]]; then
    echo "[RESOURCE GREEN] RAM=${MEM_PCT}% Swap=${SWAP_PCT}% | max_concurrent=${MAX_CONC} | ${ACTION}"
  elif [[ "$STATUS" == "WARN" ]]; then
    echo "[RESOURCE WARN] RAM=${MEM_PCT}% Swap=${SWAP_PCT}% (>=80% warn) | max_concurrent=${MAX_CONC} | ${ACTION}" >&2
  else
    echo "[RESOURCE BLOCKED] RAM=${MEM_PCT}% Swap=${SWAP_PCT}% (>=90% cap) | max_concurrent=0 | ${ACTION}" >&2
  fi
fi

if [[ "$CHECK_SPAWN" -eq 1 && "$STATUS" == "BLOCKED" ]]; then
  exit 3
fi
