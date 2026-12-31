# -*- coding: utf-8 -*-
"""Verify examples/demo output against the fixed-seed block in README.md.

Usage:
    python scripts/check_demo.py [project_dir]

Requires cjc and cjpm on PATH (activate the Cangjie SDK first).
"""
import difflib
import os
import re
import subprocess
import sys

MARKER = "`Faker(42u64)` 的示例输出："


def read_expected(readme_path):
    with open(readme_path, encoding="utf-8") as f:
        text = f.read()
    marker_pos = text.find(MARKER)
    if marker_pos < 0:
        raise RuntimeError("README demo marker not found")
    start = text.find("```text", marker_pos)
    if start < 0:
        raise RuntimeError("README demo text block not found")
    start = text.find("\n", start) + 1
    end = text.find("```", start)
    if end < 0:
        raise RuntimeError("unterminated README demo text block")
    return text[start:end].rstrip("\n").splitlines()


def actual_output(project_dir):
    demo_dir = os.path.join(project_dir, "examples", "demo")
    try:
        proc = subprocess.run(
            ["cjpm", "run"],
            cwd=demo_dir,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
    except OSError as exc:
        raise RuntimeError("failed to run cjpm: %s" % exc)
    stdout = proc.stdout.decode("utf-8", errors="replace")
    stderr = proc.stderr.decode("utf-8", errors="replace")
    if proc.returncode != 0:
        raise RuntimeError(
            "cjpm run failed (exit %d):\n%s%s" % (proc.returncode, stdout, stderr)
        )
    stdout = re.sub(r"\x1b\[[0-9;]*m", "", stdout)
    lines = stdout.replace("\r\n", "\n").replace("\r", "\n").split("\n")
    while lines and lines[-1].strip() == "":
        lines.pop()
    if lines and lines[-1].strip() == "cjpm run finished":
        lines.pop()
    while lines and lines[-1].strip() == "":
        lines.pop()
    return lines


def main():
    if len(sys.argv) > 1:
        project_dir = os.path.abspath(sys.argv[1])
    else:
        project_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    try:
        expected = read_expected(os.path.join(project_dir, "README.md"))
        actual = actual_output(project_dir)
    except RuntimeError as exc:
        print("check_demo: %s" % exc)
        return 1
    if actual == expected:
        print("demo output matches README (%d lines)" % len(expected))
        return 0
    print("demo output differs from README:")
    for line in difflib.unified_diff(
        expected, actual, fromfile="README.md", tofile="examples/demo", lineterm=""
    ):
        print(line)
    return 1


if __name__ == "__main__":
    sys.exit(main())
