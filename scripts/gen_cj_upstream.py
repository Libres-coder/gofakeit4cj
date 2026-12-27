# -*- coding: utf-8 -*-
"""Generate Cangjie data tables + simple pick-based API methods from the
gofakeit upstream snapshot (gofakeit_data.json) and Go sources.

Usage:
    python gen_cj_upstream.py <gofakeit_repo> <gofakeit_data.json> <project_dir>
"""
import glob
import json
import os
import re
import sys

GO_REPO, DATA_JSON, PROJ = sys.argv[1], sys.argv[2], sys.argv[3]
DATA = json.load(open(DATA_JSON, encoding="utf-8"))
CAT_TO_VAR = DATA.get("Data", {})

RESERVED = {"quote", "match", "type", "func", "var", "let", "class", "interface", "enum", "struct", "extend",
            "import", "package", "public", "private", "protected", "internal", "static", "open", "abstract",
            "sealed", "override", "redef", "operator", "init", "main", "macro", "spawn", "sync", "synchronized",
            "unsafe", "foreign", "is", "as", "in", "where", "if", "else", "while", "for", "do", "try", "catch",
            "finally", "throw", "return", "break", "continue", "this", "super", "true", "false", "null", "none"}


def cj_str(s):
    out = []
    for ch in s:
        o = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif o < 0x20 or o > 0x7E:
            out.append("\\u{%X}" % o)
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def cname(var, key):
    n = f"D_{var}_{key}".upper()
    return re.sub(r"[^A-Za-z0-9_]", "_", n)


def emit_data():
    lines = ["package gofakeit4cj", "",
             "// AUTO-GENERATED from brianvoe/gofakeit data package (MIT License; see NOTICE).",
             "// Regenerate with scripts/gen_cj_upstream.py — do not edit by hand.", ""]
    skip_vars = {"Data", "CreditCards", "ISBNRules", "ColorsNice"}
    index = {}
    for var in sorted(DATA):
        if var in skip_vars:
            continue
        val = DATA[var]
        if not isinstance(val, dict):
            continue
        for key in val:
            arr = val[key]
            if not (isinstance(arr, list) and all(isinstance(x, str) for x in arr)):
                continue
            name = cname(var, key)
            index[(var, key)] = name
            items = [cj_str(x) for x in arr]
            lines.append(f"let {name}: Array<String> = [")
            if items:
                for i in range(0, len(items), 8):
                    chunk = items[i:i + 8]
                    is_last = i + 8 >= len(items)
                    lines.append("    " + ", ".join(chunk) + ("" if is_last else ","))
            lines.append("]")
            lines.append("")
    nice = DATA.get("ColorsNice", [])
    lines.append("let D_COLORS_NICE: Array<Array<String>> = [")
    for idx, pal in enumerate(nice):
        comma = "" if idx == len(nice) - 1 else ","
        lines.append("    [" + ", ".join(cj_str(x) for x in pal) + "]" + comma)
    lines.append("]")
    lines.append("")
    cct = DATA.get("CreditCardTypes", [])
    lines.append("let D_CREDIT_CARD_TYPES: Array<String> = [" + ", ".join(cj_str(x) for x in cct) + "]")
    lines.append("")
    # Categories(): category name -> sorted sub-category keys (upstream data.Data).
    cat_names = []
    cat_keys = []
    for cat in sorted(CAT_TO_VAR):
        var = CAT_TO_VAR[cat]
        val = DATA.get(var)
        if isinstance(val, dict):
            cat_names.append(cat)
            cat_keys.append(sorted(val.keys()))
    lines.append("let D_CATEGORY_NAMES: Array<String> = [" + ", ".join(cj_str(x) for x in cat_names) + "]")
    lines.append("")
    lines.append("let D_CATEGORY_SUBKEYS: Array<Array<String>> = [")
    for idx, keys in enumerate(cat_keys):
        comma = "" if idx == len(cat_keys) - 1 else ","
        lines.append("    [" + ", ".join(cj_str(x) for x in keys) + "]" + comma)
    lines.append("]")
    lines.append("")
    out = os.path.join(PROJ, "src", "upstream_data.cj")
    open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print("wrote", out, "arrays:", len(index) + 4)
    return index


def match_brace(src, open_idx):
    depth = 0
    i = open_idx
    n = len(src)
    while i < n:
        c = src[i]
        if src.startswith("//", i):
            j = src.find("\n", i)
            i = n if j < 0 else j + 1
            continue
        if src.startswith("/*", i):
            j = src.find("*/", i + 2)
            i = n if j < 0 else j + 2
            continue
        if c == '"':
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == '"':
                    i += 1
                    break
                i += 1
            continue
        if c == "`":
            j = src.find("`", i + 1)
            i = n if j < 0 else j + 1
            continue
        if c == "'":
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == "'":
                    i += 1
                    break
                i += 1
            continue
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1


def exported_and_impls():
    res = []
    for fn in sorted(glob.glob(os.path.join(GO_REPO, "*.go"))):
        base = os.path.basename(fn)
        if base.endswith("_test.go"):
            continue
        src = open(fn, encoding="utf-8", errors="replace").read()
        wrappers = re.findall(
            r'^func ([A-Z][A-Za-z0-9_]*)\(([^)]*)\)\s*([^{\n]+)\{\s*return ([a-z][A-Za-z0-9_]*)\(GlobalFaker\)\s*\}',
            src, re.M)
        impls = {}
        for m in re.finditer(r'^func ([a-z][A-Za-z0-9_]*)\(f \*Faker\)\s*([^{\n]+)\{', src, re.M):
            open_idx = m.end() - 1
            close_idx = match_brace(src, open_idx)
            if close_idx < 0:
                continue
            impls[m.group(1)] = (m.group(2).strip(), src[open_idx + 1:close_idx])
        for exp, args, rtype, impl in wrappers:
            if args.strip() != "" or impl not in impls:
                continue
            sig, body = impls[impl]
            b = " ".join(body.split())
            mm = re.match(r'^return getRandValue\(f, \[\]string\{"([a-zA-Z0-9_]+)",\s*"([a-zA-Z0-9_]+)"\}\)$', b)
            if not mm or rtype.strip() != "string":
                continue
            res.append((exp, mm.group(1), mm.group(2), base))
    return res


def lower_camel(name):
    for pre in ("HTTP", "URL", "IP", "ISBN", "UPC", "SSN", "EIN", "UUID", "IATA"):
        if name.startswith(pre) and len(name) > len(pre) and name[len(pre)].isupper():
            return pre.lower() + name[len(pre):]
    return name[0].lower() + name[1:]


SKIP_EXPORTED = {"StateAbr"}  # covered by existing hand-written stateAbbrev()


def main():
    index = emit_data()
    ours = set()
    for f in glob.glob(os.path.join(PROJ, "src", "*.cj")):
        if os.path.basename(f).startswith("upstream_"):
            continue
        ours.update(re.findall(r"public func ([a-zA-Z0-9_]+)\(", open(f, encoding="utf-8").read()))
    picks = exported_and_impls()
    gen = []
    skipped = []
    ours_lower = {o.lower() for o in ours}
    for exp, cat, key, base in picks:
        if exp in SKIP_EXPORTED:
            skipped.append((exp, cat, key, "manual skip", base))
            continue
        var = CAT_TO_VAR.get(cat)
        if var is None or (var, key) not in index:
            skipped.append((exp, cat, key, "no data", base))
            continue
        name = lower_camel(exp)
        if name in RESERVED:
            name = name + "Value"
        if name in ours or name.lower() in ours_lower or name in [g[0] for g in gen]:
            skipped.append((exp, cat, key, "name exists", base))
            continue
        gen.append((name, exp, index[(var, key)], cat, key, base))
    lines = ["package gofakeit4cj", "",
             "// AUTO-GENERATED pick-based API methods (upstream gofakeit, MIT License).",
             "// Regenerate with scripts/gen_cj_upstream.py — do not edit by hand.", ""]
    for name, exp, const, cat, key, base in gen:
        lines.append("extend Faker {")
        lines.append(f"    /// Upstream gofakeit `{exp}`: random `{cat}.{key}` entry.")
        lines.append(f"    public func {name}(): String {{")
        lines.append(f"        return {const}[nextIndex({const}.size)]")
        lines.append("    }")
        lines.append("}")
        lines.append("")
    out = os.path.join(PROJ, "src", "upstream_pick.cj")
    open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    with open(os.path.join(PROJ, "scripts", "generated_methods.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump([g[0] for g in gen], f, ensure_ascii=False, indent=1)
    print("generated methods:", len(gen), "skipped:", len(skipped))
    for s in skipped[:8]:
        print("  skip:", s)


if __name__ == "__main__":
    main()
