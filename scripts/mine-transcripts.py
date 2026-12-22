#!/usr/bin/env python3
"""Read-only deterministic transcript miner for Antigravity CLI logs.

Extracts recurring failure modes, retry signals, and user correction cues from
compact `transcript.jsonl` files to feed `/reflect`, `/correct`, and
`core/skills/` without reading `.env` secrets or session databases.
"""

from __future__ import annotations

import argparse
import collections
import json
import os
import re
import sys
from pathlib import Path
from typing import Any

SECRET_PATTERNS = [
    re.compile(r"(?<![A-Za-z0-9_])AKIA[0-9A-Z]{16}"),
    re.compile(r"(?<![A-Za-z0-9_])ghp_[A-Za-z0-9]{36}"),
    re.compile(r"(?<![A-Za-z0-9_])github_pat_[A-Za-z0-9_]{20,}"),
    re.compile(r"(?<![A-Za-z0-9_])sk-(?:proj-|ant-api[0-9]*-)[A-Za-z0-9_-]{20,}"),
    re.compile(r"(?<![A-Za-z0-9_])sk-[A-Za-z0-9]{20,}"),
    re.compile(r"(?<![A-Za-z0-9_])AIza[0-9A-Za-z_-]{35}"),
    re.compile(r"Bearer\s+[A-Za-z0-9._\-]{16,}"),
    re.compile(r"-----BEGIN (?:[A-Z ]+ )?PRIVATE KEY-----"),
]

SIGNAL_PATTERNS: dict[str, re.Pattern[str]] = {
    "gate_failure": re.compile(r"\b(FAIL|FAILED|HYGIENE GATE: FAIL|CIRCUIT_OPEN|BLOCKED)\b"),
    "nonzero_exit": re.compile(r"Command exited with code [1-9][0-9]*"),
    "sandbox_block": re.compile(r"(read-only file system|Could not resolve host|tool call denied)"),
    "user_correction": re.compile(
        r"\b(jangan|salah|keliru|bentrok|celah|rollback|revert|stop|do not|never do)\b",
        re.IGNORECASE,
    ),
    "skill_or_tool_error": re.compile(r"(Encountered error in tool execution|FileNotFoundError|PermissionError)"),
}


def redact(text: str) -> str:
    cleaned = text
    for pattern in SECRET_PATTERNS:
        cleaned = pattern.sub("[REDACTED]", cleaned)
    return cleaned


def extract_text(record: Any) -> str:
    if isinstance(record, str):
        return record
    if isinstance(record, dict):
        parts: list[str] = []
        for key in ("text", "content", "message", "output", "error", "summary"):
            val = record.get(key)
            if isinstance(val, str):
                parts.append(val)
            elif isinstance(val, (list, dict)):
                parts.append(extract_text(val))
        return "\n".join(p for p in parts if p)
    if isinstance(record, list):
        return "\n".join(extract_text(item) for item in record)
    return ""


def find_transcripts(root: Path, limit: int) -> list[Path]:
    if root.is_file() and root.name == "transcript.jsonl":
        return [root]
    found = sorted(
        root.rglob("transcript.jsonl"),
        key=lambda p: p.stat().st_mtime,
        reverse=True,
    )
    return found[:limit]


def mine(root: Path, limit: int, max_examples: int) -> dict[str, Any]:
    files = find_transcripts(root, limit)
    counts: collections.Counter[str] = collections.Counter()
    examples: dict[str, list[dict[str, str]]] = {k: [] for k in SIGNAL_PATTERNS}
    total_lines = 0

    for path in files:
        convo_id = path.parent.parent.parent.name if len(path.parents) >= 3 else path.parent.name
        try:
            raw_lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue

        for line_no, raw in enumerate(raw_lines, start=1):
            total_lines += 1
            text = raw
            try:
                parsed = json.loads(raw)
                extracted = extract_text(parsed)
                if extracted:
                    text = extracted
            except json.JSONDecodeError:
                pass

            for label, pattern in SIGNAL_PATTERNS.items():
                if pattern.search(text):
                    counts[label] += 1
                    if len(examples[label]) < max_examples:
                        snippet = redact(" ".join(text.split()))[:180]
                        examples[label].append(
                            {
                                "conversation": convo_id,
                                "line": str(line_no),
                                "snippet": snippet,
                            }
                        )

    return {
        "root": str(root),
        "conversations_scanned": len(files),
        "lines_scanned": total_lines,
        "signal_counts": dict(counts),
        "examples": examples,
    }


def render_markdown(report: dict[str, Any]) -> str:
    lines = [
        "# Transcript Mining Report",
        "",
        f"- **Conversations scanned:** {report['conversations_scanned']}",
        f"- **Lines scanned:** {report['lines_scanned']}",
        "",
        "## Recurring Signal Counts",
        "",
        "| Signal | Hits |",
        "|---|---|",
    ]
    counts = report["signal_counts"]
    if not counts:
        lines.append("| (none) | 0 |")
    else:
        for key, val in sorted(counts.items(), key=lambda kv: (-kv[1], kv[0])):
            lines.append(f"| `{key}` | {val} |")

    lines.append("")
    lines.append("## Sample Snippets (Secret-Redacted)")
    for label, items in report["examples"].items():
        if not items:
            continue
        lines.append("")
        lines.append(f"### `{label}`")
        for item in items:
            lines.append(f"- `{item['conversation']}` (L{item['line']}): {item['snippet']}")

    return "\n".join(lines) + "\n"


def main() -> int:
    default_root = Path(os.environ.get("HOME", ".")) / ".gemini" / "antigravity-cli" / "brain"
    parser = argparse.ArgumentParser(description="Mine Antigravity compact transcripts for recurring failure modes.")
    parser.add_argument("--dir", type=Path, default=default_root, help="Root brain directory or transcript.jsonl path")
    parser.add_argument("--limit", type=int, default=20, help="Maximum recent conversations to scan")
    parser.add_argument("--max-examples", type=int, default=3, help="Max redacted snippets per signal")
    parser.add_argument("--json", action="store_true", help="Output JSON instead of Markdown")
    args = parser.parse_args()

    if not args.dir.exists():
        print(f"Error: transcript root not found: {args.dir}", file=sys.stderr)
        return 1

    report = mine(args.dir, args.limit, args.max_examples)
    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(render_markdown(report), end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
