# -*- coding: utf-8 -*-
"""Dependency-free parser for the cjcov HTML index (cov_report/index.html).

Usage:
    python scripts/coverage_summary.py cov_report/index.html [--gate 90]

Prints line/branch coverage for all files and for "logic" files (production
sources excluding the immutable data tables `src/data_*.cj` and all test files
`src/test/*_test.cj`), and fails (exit code 1) when the logic line coverage is below
the gate threshold.
"""
import argparse
import re
import sys
from html.parser import HTMLParser


def parse(path):
    """Parse cjcov index.html with regex (its nested tables defeat HTML parsers)."""
    with open(path, encoding="utf-8", errors="replace") as f:
        html = f.read()
    anchors = list(re.finditer(r'<td class="coverFile"[^>]*><a href="[^"]+">([^<]+)</a></td>', html))
    rows = []
    for i, m in enumerate(anchors):
        name = m.group(1).replace("\\", "/").split("/")[-1].strip()
        chunk = html[m.end(): anchors[i + 1].start() if i + 1 < len(anchors) else len(html)]
        cells = re.findall(r'<td class="CoverValue"[^>]*>([^<]+)</td>', chunk)
        nums = [c.strip() for c in cells if re.match(r"^\s*\d+\s*/\s*\d+\s*$", c)]
        if len(nums) < 2:
            continue
        lm = re.match(r"^\s*(\d+)\s*/\s*(\d+)\s*$", nums[0])
        bm = re.match(r"^\s*(\d+)\s*/\s*(\d+)\s*$", nums[1])
        rows.append({"name": name,
                     "lh": int(lm.group(1)), "lt": int(lm.group(2)),
                     "bh": int(bm.group(1)), "bt": int(bm.group(2))})
    return rows


def pct(h, t):
    return 100.0 * h / t if t else 0.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("index_html")
    ap.add_argument("--gate", type=float, default=90.0, help="minimum logic line coverage %%")
    args = ap.parse_args()
    rows = parse(args.index_html)
    if not rows:
        print("ERROR: no coverage rows parsed from", args.index_html)
        return 1
    all_h = sum(r["lh"] for r in rows)
    all_t = sum(r["lt"] for r in rows)
    all_bh = sum(r["bh"] for r in rows)
    all_bt = sum(r["bt"] for r in rows)
    logic = [r for r in rows if not r["name"].startswith("data_") and r["name"] != "upstream_data.cj" and not r["name"].endswith("_test.cj")]
    lg_h = sum(r["lh"] for r in logic)
    lg_t = sum(r["lt"] for r in logic)
    lg_bh = sum(r["bh"] for r in logic)
    lg_bt = sum(r["bt"] for r in logic)

    print("file coverage:")
    for r in rows:
        print(f"  {r['name']:<22} lines {r['lh']:>4}/{r['lt']:<4} {pct(r['lh'], r['lt']):6.1f}%  branches {r['bh']:>4}/{r['bt']:<4} {pct(r['bh'], r['bt']):5.1f}%")
    print(f"ALL   lines {all_h}/{all_t} = {pct(all_h, all_t):.1f}%  branches {all_bh}/{all_bt} = {pct(all_bh, all_bt):.1f}% (experimental metric)")
    print(f"LOGIC lines {lg_h}/{lg_t} = {pct(lg_h, lg_t):.1f}%  branches {lg_bh}/{lg_bt} = {pct(lg_bh, lg_bt):.1f}% (experimental metric)")
    print(f"GATE  logic line coverage >= {args.gate:.1f}%: {'PASS' if pct(lg_h, lg_t) >= args.gate else 'FAIL'}")
    return 0 if pct(lg_h, lg_t) >= args.gate else 1


if __name__ == "__main__":
    sys.exit(main())
