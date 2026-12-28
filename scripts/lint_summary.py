# -*- coding: utf-8 -*-
"""Parse a cjlint JSON report, enforce mandatory == 0 and reconcile the
registered suggestion exemptions (exact count per rule).

Usage:
    python scripts/lint_summary.py cjlint_report.json scripts/cjlint_exemptions.json [--toolchain-version "Cangjie Compiler: 1.2.0 (cjnative)"]

Some cjlint releases ship with slightly different heuristic counts for a rule.
An exemption may carry `expectedByToolchain` to pin the exact count for a
specific toolchain. Keys may be "major.minor.patch" (checked first, e.g. "1.0.5")
or "major.minor" (e.g. "1.2"); otherwise `expected` applies. Counts are still
reconciled exactly for the active toolchain.
"""
import argparse
import collections
import json
import sys


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("report")
    ap.add_argument("exemptions")
    ap.add_argument("--toolchain-version", default="")
    args = ap.parse_args()
    with open(args.report, encoding="utf-8") as f:
        items = json.load(f)
    with open(args.exemptions, encoding="utf-8") as f:
        reg = json.load(f)
    import re
    full = ""
    minor = ""
    m = re.search(r"(\d+)\.(\d+)(?:\.(\d+))?", args.toolchain_version)
    if m:
        minor = f"{m.group(1)}.{m.group(2)}"
        full = f"{minor}.{m.group(3)}" if m.group(3) else minor

    def expected_for(e):
        by = e.get("expectedByToolchain") or {}
        if full and full in by:
            return by[full], full
        if minor and minor in by:
            return by[minor], minor
        return e["expected"], ""

    expected = {}
    pinned = {}
    for e in reg.get("exemptions", []):
        exp, key = expected_for(e)
        expected[e["rule"]] = exp
        if key:
            pinned[e["rule"]] = key

    by_level = collections.Counter(i.get("defectLevel") for i in items)
    by_rule = collections.Counter(i.get("defectType") for i in items)
    mandatory = [i for i in items if i.get("defectLevel") != "SUGGESTIONS"]
    toolchain = args.toolchain_version.strip() or "unknown"
    print(f"cjlint: total={len(items)} mandatory={len(mandatory)} suggestions={len(items) - len(mandatory)} toolchain={toolchain}")
    ok = True
    if mandatory:
        ok = False
        print("FAIL: mandatory findings present:")
        for i in mandatory:
            print(f"  - {i.get('defectType')} {i.get('file')}:{i.get('line')} {i.get('description', '')[:120]}")
    unexpected = sorted(r for r in by_rule if r not in expected)
    if unexpected:
        ok = False
        print("FAIL: unregistered suggestion rules:", ", ".join(unexpected))
    mismatched = []
    for rule, count in sorted(by_rule.items()):
        exp = expected.get(rule, 0)
        status = "OK" if exp == count else "MISMATCH"
        tag = f" [{pinned[rule]}]" if rule in pinned else ""
        print(f"  {rule:<58} actual={count:<3} registered={exp:<3}{tag} {status}")
        if exp != count:
            ok = False
            mismatched.append(rule)
    for rule in sorted(expected):
        if rule not in by_rule and expected[rule] != 0:
            ok = False
            print(f"  {rule:<58} actual=0   registered={expected[rule]:<3} STALE")
    if mismatched:
        print("FAIL: exemption registry out of sync for:", ", ".join(mismatched))
    print("RESULT:", "PASS" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
