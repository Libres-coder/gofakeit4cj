#!/usr/bin/env bash
# gofakeit4cj quality gate.
# Gates:
#   1. cjpm build
#   2. cjpm test            (FAILED=0, ERROR=0)
#   3. cjpm test --coverage + cjcov, logic line coverage >= 90%
#   4. cjlint: mandatory == 0, suggestion exemptions reconciled exactly
# Usage: bash scripts/quality_gate.sh   (Git Bash on Windows or Linux)
set -uo pipefail
cd "$(dirname "$0")/.."

PY=python
command -v python >/dev/null 2>&1 || PY=python3

# Locate a Cangjie SDK providing both cjc and cjpm if they are not already on PATH.
if ! { command -v cjc >/dev/null 2>&1 && command -v cjpm >/dev/null 2>&1; }; then
    for cand in "${CANGJIE_HOME:-}" "$HOME/root/opt/cangjie0100" /c/Users/LiuDing/root/opt/cangjie0100 "$HOME/cangjie-sdk"; do
        if [ -n "$cand" ] && [ -f "$cand/bin/cjc.exe" -o -x "$cand/bin/cjc" ] && [ -f "$cand/tools/bin/cjpm.exe" -o -x "$cand/tools/bin/cjpm" ]; then
            export CANGJIE_HOME="$cand"
            export PATH="$cand/bin:$cand/tools/bin:$cand/tools/lib:$cand/runtime/lib/windows_x86_64_llvm:$cand/runtime/lib/linux_x86_64_cjnative:$PATH"
            break
        fi
    done
fi

fails=0
echo "================ gofakeit4cj quality gate ================"
cjc_version=""
if command -v cjc >/dev/null 2>&1; then
    cjc_version="$(cjc --version 2>&1 | head -1)"
    echo "cjc: ${cjc_version}"
else
    echo "cjc: NOT FOUND"; fails=$((fails+1))
fi

# 1. build (clean first so artifacts from a different Cangjie version never mix)
cjpm clean > /dev/null 2>&1 || true
if cjpm build > /tmp/gf_build.log 2>&1; then
    echo "[PASS] cjpm build"
else
    echo "[FAIL] cjpm build"; tail -n 20 /tmp/gf_build.log; fails=$((fails+1))
fi

# 2. tests
if cjpm test > /tmp/gf_test.log 2>&1; then
    sed -E $'s/\x1b\\[[0-9;]*m//g' /tmp/gf_test.log > /tmp/gf_test_clean.log 2>/dev/null || cp /tmp/gf_test.log /tmp/gf_test_clean.log
    total=$(grep -a "Summary: TOTAL" /tmp/gf_test_clean.log | tail -1 | sed -E 's/.*TOTAL: ([0-9]+).*/\1/')
    passed=$(grep -aE "PASSED: +[0-9]+" /tmp/gf_test_clean.log | tail -1 | sed -E 's/.*PASSED: +([0-9]+).*/\1/')
    failed=$(grep -aE "FAILED: +[0-9]+" /tmp/gf_test_clean.log | tail -1 | sed -E 's/.*FAILED: +([0-9]+).*/\1/')
    echo "[PASS] cjpm test (total=${total:-?} passed=${passed:-?} failed=${failed:-?})"
else
    echo "[FAIL] cjpm test"; tail -n 20 /tmp/gf_test.log; fails=$((fails+1))
fi

# 3. coverage
rm -rf cov_output cov_report
# src/macros is a compile-time macro package (cpx executes it inside the compiler,
# so it has no runtime coverage counters); cjcov excludes it. Its output is
# exercised by the @FakeFill tests in src/test/struct_fake_test.cj.
if cjpm test --coverage > /tmp/gf_cov.log 2>&1 && cjcov -r . -o cov_report --html-details -b -e "src/macros" > /tmp/gf_cjcov.log 2>&1; then
    if $PY scripts/coverage_summary.py cov_report/index.html --gate 90; then
        echo "[PASS] coverage gate (logic line coverage >= 90%)"
    else
        echo "[FAIL] coverage gate"; fails=$((fails+1))
    fi
else
    echo "[FAIL] coverage run"; tail -n 20 /tmp/gf_cov.log; tail -n 20 /tmp/gf_cjcov.log; fails=$((fails+1))
fi

# 4. lint
rm -f cjlint_report.json
if cjlint -f src -e "upstream_data.cj" -o cjlint_report.json > /tmp/gf_lint.log 2>&1; then
    :
fi
if [ -f cjlint_report.json ] && $PY scripts/lint_summary.py cjlint_report.json scripts/cjlint_exemptions.json --toolchain-version "${cjc_version}"; then
    echo "[PASS] cjlint gate (mandatory=0, exemptions reconciled)"
else
    echo "[FAIL] cjlint gate"; fails=$((fails+1))
fi

echo "----------------------------------------------------------"
if [ "$fails" -eq 0 ]; then
    echo "RESULT: PASS (all gates green)"
    exit 0
else
    echo "RESULT: $fails gate(s) failed"
    exit 1
fi
