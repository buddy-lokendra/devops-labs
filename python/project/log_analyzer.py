#!/usr/bin/env python3
"""Summarize common severities and IP addresses in a text log file."""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path

SEVERITIES = ("CRITICAL", "ERROR", "WARNING", "WARN", "INFO", "DEBUG")
IP_PATTERN = re.compile(r"(?<![\w.])(?:\d{1,3}\.){3}\d{1,3}(?![\w.])")


def analyze(path: Path, top: int = 5) -> dict:
    counts: Counter[str] = Counter()
    ips: Counter[str] = Counter()
    total_lines = 0

    with path.open("r", encoding="utf-8", errors="replace") as log_file:
        for line in log_file:
            total_lines += 1
            upper = line.upper()
            for severity in SEVERITIES:
                if re.search(rf"\b{severity}\b", upper):
                    counts[severity] += 1
                    break
            ips.update(IP_PATTERN.findall(line))

    return {
        "file": str(path),
        "total_lines": total_lines,
        "severity_counts": {severity: counts[severity] for severity in SEVERITIES if counts[severity]},
        "top_ips": [{"ip": ip, "count": count} for ip, count in ips.most_common(top)],
    }


def render_text(report: dict) -> str:
    lines = [f"Log summary: {report['file']}", f"Total lines: {report['total_lines']}", "", "Severity counts:"]
    if report["severity_counts"]:
        lines.extend(f"  {level:<8} {count}" for level, count in report["severity_counts"].items())
    else:
        lines.append("  No standard severity labels found.")
    lines.extend(("", "Top IP addresses:"))
    if report["top_ips"]:
        lines.extend(f"  {item['ip']:<16} {item['count']}" for item in report["top_ips"])
    else:
        lines.append("  No IPv4 addresses found.")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Summarize severity levels and IPv4 addresses in a log file.")
    parser.add_argument("logfile", type=Path, help="path to a plain-text log file")
    parser.add_argument("--top", type=int, default=5, help="number of frequent IPs to show (default: 5)")
    parser.add_argument("--json", action="store_true", help="print the report as JSON")
    args = parser.parse_args()

    if args.top < 0:
        parser.error("--top must be zero or greater")
    if not args.logfile.is_file():
        print(f"Error: file not found: {args.logfile}", file=sys.stderr)
        return 2

    report = analyze(args.logfile, args.top)
    print(json.dumps(report, indent=2) if args.json else render_text(report))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
