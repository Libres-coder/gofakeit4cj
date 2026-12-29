# -*- coding: utf-8 -*-
"""Generate src/template_faker_funcs.cj: zero-arg Faker methods exposed to the
Go text/template subset used by Faker.template / Faker.markdown.

Usage:
    python scripts/gen_template_funcs.py <gofakeit-clone> <project_dir>

Upstream's templateFuncMap uses reflection to expose every exported *Faker
method. Cangjie has no reflection, so zero-argument methods are mapped into
lookup functions here; parameterized methods live in template_faker_params.cj.
"""
import glob
import os
import re
import sys

GO_REPO = sys.argv[1]
PROJ = sys.argv[2]

# Go method names whose port method name does not follow lowerCamel of the Go name.
MANUAL = {
    "Address": "addressInfo",
    "Job": "jobInfo",
    "Quote": "quoteText",
    "StateAbr": "stateAbbrev",
    "RGBColor": "rgbColor",
    "HSLColor": "hslColor",
    "NanoSecond": "nanosecond",
    "WeekDay": "weekday",
    "TimeZone": "timezone",
    "ID": "id",
    "UUID": "uuid",
    "URL": "url",
    "IPv4Address": "ipv4Address",
    "IPv6Address": "ipv6Address",
    "APIUserAgent": "apiUserAgent",
    "SSN": "ssn",
    "EIN": "ein",
}

# Not exposed by upstream templateFuncMap or not ported yet.
EXCLUDE = {
    "RandomMapKey", "SQL", "Template", "Seed", "Struct", "Slice",
    "Image", "ImageJpeg", "ImagePng", "EmailText",
    # Handled as parameterized methods (nil/no-options arguments).
    "CSV", "JSON", "XML", "FixedWidth", "Svg", "ProductISBN", "Markdown",
    "CreditCardNumber",
}

# PascalCase names already handled in template_faker_params.cj, so extra
# convenience methods of this port must not duplicate them.
PARAM_NAMES = {
    "Bothify", "Capitalize", "Generate", "Lexify", "Numerify", "Regex",
    "ShuffleString", "LetterCase", "LetterN", "DigitN", "LogLevel",
    "RandomString", "RandomStringFrom", "URLSlug", "DateRange", "Price",
    "Number", "NumberOrMin", "IntN", "Int64Below", "UintN", "UintRange",
    "Float32Range", "Float64Range", "Float64Below", "HexUint", "Dice",
    "RandomInt", "RandomUint", "Teams", "Weighted", "Password", "Paragraph",
    "Sentence", "LoremIpsumSentence", "LoremIpsumParagraph",
    "LatitudeInRange", "LongitudeInRange", "ImageUrl", "ImageURL",
    "CSV", "JSON", "XML", "FixedWidth", "Svg", "ProductISBN", "Markdown",
    "CreditCardNumber", "SQL", "Template", "RandomMapKey",
}


def lower_camel(name):
    for pre in ("HTTP", "URL", "IP", "ISBN", "UPC", "SSN", "EIN", "UUID", "IATA"):
        if name.startswith(pre) and len(name) > len(pre) and name[len(pre)].isupper():
            return pre.lower() + name[len(pre):]
    return name[0].lower() + name[1:]


def our_faker_methods():
    methods = {}
    for path in sorted(glob.glob(os.path.join(PROJ, "src", "*.cj"))):
        if path.endswith("_test.cj"):
            continue
        lines = open(path, encoding="utf-8").read().splitlines()
        depth = 0
        in_faker = False
        faker_depth = 0
        for line in lines:
            if not in_faker and re.search(r"\b(extend Faker|class Faker)\b", line):
                in_faker = True
                faker_depth = depth
            if in_faker:
                m = re.match(
                    r"\s+public (?:static )?func ([A-Za-z0-9_]+)(<[^>]*>)?\s*\(([^)]*)\)\s*(?::\s*([^{]+))?",
                    line,
                )
                if m:
                    sig = (m.group(3).strip(), (m.group(4) or "").strip())
                    methods.setdefault(m.group(1), []).append(sig)
            depth += line.count("{") - line.count("}")
            if in_faker and depth <= faker_depth and line.strip() == "}":
                in_faker = False
    return methods


def upstream_zero_arg_methods():
    result = []
    for path in sorted(glob.glob(os.path.join(GO_REPO, "*.go"))):
        if path.endswith("_test.go"):
            continue
        src = open(path, encoding="utf-8", errors="replace").read()
        for m in re.finditer(
            r"^func \(f \*Faker\) ([A-Z][A-Za-z0-9_]*)\s*\(([^\n]*?)\)\s*([^\n{]*)\{",
            src,
            re.M,
        ):
            name, args, ret = m.group(1), m.group(2).strip(), m.group(3).strip()
            if args:
                continue
            if not ret or ret == "error":
                continue
            result.append(name)
    return result


def is_zero_arg(methods, name):
    for args, _ in methods.get(name, []):
        if args == "":
            return True
    return False


def main():
    ours = our_faker_methods()
    mapping = {}
    skipped = []
    for go_name in sorted(set(upstream_zero_arg_methods())):
        if go_name in EXCLUDE:
            continue
        target = MANUAL.get(go_name, lower_camel(go_name))
        if target in ours and is_zero_arg(ours, target):
            mapping[go_name] = target
        else:
            skipped.append(go_name)
    for method_name in sorted(ours):
        if not is_zero_arg(ours, method_name):
            continue
        exported = method_name[0].upper() + method_name[1:]
        if exported in mapping or exported in PARAM_NAMES or exported in EXCLUDE:
            continue
        mapping[exported] = method_name

    entries = sorted(mapping.items())
    chunk_size = 40
    chunks = [entries[i:i + chunk_size] for i in range(0, len(entries), chunk_size)]
    lines = [
        "package gofakeit4cj",
        "",
        "// AUTO-GENERATED by scripts/gen_template_funcs.py — do not edit by hand.",
        "// Maps Go text/template function names to zero-argument Faker methods.",
        "",
    ]
    for idx, chunk in enumerate(chunks):
        lines.append("func templateZeroArgLookup%d(name: String): ?(Faker) -> Any {" % idx)
        lines.append("    match (name) {")
        for go_name, method_name in chunk:
            lines.append(
                '        case "%s" => return Some({faker: Faker => faker.%s()})' % (go_name, method_name)
            )
        lines.append("        case _ => return None")
        lines.append("    }")
        lines.append("}")
        lines.append("")
    lines.append("func templateFakerZeroArgLookup(name: String): ?(Faker) -> Any {")
    for idx in range(len(chunks)):
        lines.append("    match (templateZeroArgLookup%d(name)) {" % idx)
        lines.append("        case Some(value) => return Some(value)")
        lines.append("        case None => ()")
        lines.append("    }")
    lines.append("    return None")
    lines.append("}")
    out = os.path.join(PROJ, "src", "template_faker_funcs.cj")
    open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    # Also generate a smoke test that invokes every generated zero-arg entry,
    # so the generated dispatch stays fully covered.
    test_lines = [
        "package gofakeit4cj.test",
        "",
        "import gofakeit4cj.*",
        "",
        "import std.unittest.*",
        "import std.unittest.testmacro.*",
        "",
        "// AUTO-GENERATED by scripts/gen_template_funcs.py - do not edit by hand.",
        "",
        "@Test",
        "class TemplateFakerFuncsTest {",
        "    @TestCase",
        "    func testAllZeroArgTemplateFunctions(): Unit {",
        "        let names = [",
    ]
    for idx, (go_name, _method) in enumerate(entries):
        comma = "," if idx + 1 < len(entries) else ""
        test_lines.append('            "%s"%s' % (go_name, comma))
    test_lines += [
        "        ]",
        "        for (name in names) {",
        "            let f = Faker(9300)",
        '            let rendered = f.template("{{" + name + "}}")',
        "            @Assert(rendered.size > 0)",
        "        }",
        "    }",
        "}",
        "",
    ]
    test_out = os.path.join(PROJ, "src", "test", "template_faker_funcs_test.cj")
    open(test_out, "w", encoding="utf-8", newline="\n").write("\n".join(test_lines))
    print("mapped", len(entries), "functions in", len(chunks), "chunks ->", out)
    print("smoke test ->", test_out)
    print("skipped upstream methods:", ", ".join(skipped))


if __name__ == "__main__":
    main()
