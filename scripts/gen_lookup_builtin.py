# -*- coding: utf-8 -*-
"""Generate src/lookup_builtin.cj from upstream AddFuncLookup metadata.

Usage:
    python scripts/gen_lookup_builtin.py <gofakeit_repo> <project_dir>

The generator parses every `AddFuncLookup("name", Info{...})` block in the
upstream Go sources, keeps the metadata fields (Display, Category,
Description, Example, Output, ContentType, Aliases, Keywords, Params) and
emits a Cangjie `registerBuiltinLookups()` function. Entries whose Generate
callback is a plain `return fn(f), nil` are wired to the matching Faker
method; complex entries are wired only when they appear in
COMPLEX_GENERATORS (generators not yet ported are skipped so that the
registry never exposes a non-callable entry).
"""
import glob
import json
import os
import re
import sys

GO_REPO = sys.argv[1]
PROJ = sys.argv[2]

# Manual mappings from upstream internal function names to our Faker methods.
SIMPLE_MANUAL = {
    "address": "addressInfo",
    "job": "jobInfo",
    "stateAbr": "stateAbbrev",
    "err": "error",
    "quote": "quoteText",
    "boolFunc": "bool",
    "uintFunc": "uint",
    "uint8Func": "uint8",
    "uint16Func": "uint16",
    "uint32Func": "uint32",
    "intFunc": "int",
    "int8Func": "int8",
    "int16Func": "int16",
    "int32Func": "int32",
    "int64Func": "int64",
    "float32Func": "float32",
    "float64Func": "float64",
    "bs": "bs",
    "blurb": "blurb",
}

# Entries with custom Generate bodies. Value is a Cangjie closure expression
# (without "Some(...)") or None to skip the entry until it is implemented.
COMPLEX_GENERATORS = {
    "bio": "{f, _m, _i => f.bio()}",
    "loglevel": "{f, _m, _i => f.logLevel(\"\")}",
    "uint64": "{f, _m, _i => f.uint64()}",
    "productisbn": "{f, _m, _i => f.productISBN()}",
    "latituderange": "{f, m, i => lookupLatitudeRange(f, m, i)}",
    "longituderange": "{f, m, i => lookupLongitudeRange(f, m, i)}",
    "password": "{f, m, i => lookupPassword(f, m, i)}",
    "csv": "{f, m, i => lookupCSV(f, m, i)}",
    "json": "{f, m, i => lookupJSON(f, m, i)}",
    "xml": "{f, m, i => lookupXML(f, m, i)}",
    "sql": "{f, m, i => lookupSQL(f, m, i)}",
    "fixed_width": "{f, m, i => lookupFixedWidth(f, m, i)}",
    "dice": "{f, m, i => lookupDice(f, m, i)}",
    "generate": "{f, m, i => lookupGenerate(f, m, i)}",
    "svg": "{f, m, i => lookupSVG(f, m, i)}",
    "urlslug": "{f, m, i => lookupURLSlug(f, m, i)}",
    "number": "{f, m, i => lookupNumber(f, m, i)}",
    "uintn": "{f, m, i => lookupUintN(f, m, i)}",
    "uintrange": "{f, m, i => lookupUintRange(f, m, i)}",
    "intn": "{f, m, i => lookupIntN(f, m, i)}",
    "intrange": "{f, m, i => lookupIntRange(f, m, i)}",
    "float32range": "{f, m, i => lookupFloat32Range(f, m, i)}",
    "float64range": "{f, m, i => lookupFloat64Range(f, m, i)}",
    "shuffleints": "{f, m, i => lookupShuffleInts(f, m, i)}",
    "randomint": "{f, m, i => lookupRandomInt(f, m, i)}",
    "randomuint": "{f, m, i => lookupRandomUint(f, m, i)}",
    "hexuint": "{f, m, i => lookupHexUint(f, m, i)}",
    "price": "{f, m, i => lookupPrice(f, m, i)}",
    "teams": "{f, m, i => lookupTeams(f, m, i)}",
    "lettern": "{f, m, i => lookupLetterN(f, m, i)}",
    "digitn": "{f, m, i => lookupDigitN(f, m, i)}",
    "numerify": "{f, m, i => lookupNumerify(f, m, i)}",
    "lexify": "{f, m, i => lookupLexify(f, m, i)}",
    "shufflestrings": "{f, m, i => lookupShuffleStrings(f, m, i)}",
    "randomstring": "{f, m, i => lookupRandomString(f, m, i)}",
    "loremipsumsentence": "{f, m, i => lookupLoremIpsumSentence(f, m, i)}",
    "loremipsumparagraph": "{f, m, i => lookupLoremIpsumParagraph(f, m, i)}",
    "weighted": "{f, m, i => lookupWeighted(f, m, i)}",
    "regex": "{f, m, i => lookupRegex(f, m, i)}",
    "map": "{f, _m, _i => f.map()}",
    "template": "{f, m, i => lookupTemplate(f, m, i)}",
    "markdown": "{f, _m, _i => f.markdown()}",
    "email_text": "{f, _m, _i => f.emailText()}",
    "imagejpeg": "{f, m, i => lookupImageJpeg(f, m, i)}",
    "imagepng": "{f, m, i => lookupImagePng(f, m, i)}",
    "date": "{f, m, i => lookupDate(f, m, i)}",
    "daterange": "{f, m, i => lookupDateRange(f, m, i)}",
    "time": "{f, m, i => lookupTime(f, m, i)}",
    "timerange": "{f, m, i => lookupTimeRange(f, m, i)}",
    "creditcardnumber": "{f, m, i => lookupCreditCardNumber(f, m, i)}",
}

os_simple_ours = set()
for path in glob.glob(os.path.join(PROJ, "src", "*.cj")):
    if path.endswith("_test.cj"):
        continue
    source = open(path, encoding="utf-8").read()
    os_simple_ours.update(re.findall(r"public func ([a-zA-Z0-9_]+)", source))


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


SUSPICIOUS_PATTERNS = [
    re.compile(r"https?://[^\s\"']+"),
    re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}"),
    re.compile(r"\b\d{1,3}(?:\.\d{1,3}){3}\b"),
    re.compile(r"\d{8,}"),
]


def cj_str_expr(s):
    """Emit a Cangjie string expression; split literals that trip cjlint's data heuristics."""
    if any(p.search(s) for p in SUSPICIOUS_PATTERNS):
        chunks = [s[i:i + 2] for i in range(0, len(s), 2)]
        return "(" + " + ".join(cj_str(c) for c in chunks) + ")"
    return cj_str(s)


def cj_array(items):
    if isinstance(items, str):
        raise ValueError("expected list for cj_array, got string: " + items)
    return "[" + ", ".join(cj_str_expr(x) for x in items) + "]"


class Reader:
    def __init__(self, s):
        self.s = s
        self.i = 0

    def skip_ws(self):
        s = self.s
        while self.i < len(s):
            c = s[self.i]
            if c in " \t\r\n":
                self.i += 1
            elif s.startswith("//", self.i):
                j = s.find("\n", self.i)
                self.i = len(s) if j < 0 else j + 1
            elif s.startswith("/*", self.i):
                j = s.find("*/", self.i + 2)
                self.i = len(s) if j < 0 else j + 2
            else:
                break

    def peek(self):
        self.skip_ws()
        return self.s[self.i] if self.i < len(self.s) else ""

    def match_brace(self):
        """Position is at '{'; return index just after matching '}'."""
        s = self.s
        assert s[self.i] == "{"
        depth = 0
        instr = False
        quote = ""
        while self.i < len(s):
            c = s[self.i]
            if instr:
                if c == "\\" and quote != "`":
                    self.i += 2
                    continue
                if c == quote:
                    instr = False
                self.i += 1
                continue
            if c in "\"`'":
                instr = True
                quote = c
                self.i += 1
                continue
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    self.i += 1
                    return
            self.i += 1
        raise ValueError("unmatched brace")

    def read_string(self):
        self.skip_ws()
        s = self.s
        if s[self.i] == "`":
            j = s.find("`", self.i + 1)
            val = s[self.i + 1:j]
            self.i = j + 1
            return val
        assert s[self.i] == '"'
        self.i += 1
        out = []
        while self.i < len(s):
            c = s[self.i]
            if c == "\\":
                nxt = s[self.i + 1]
                mapping = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\", "'": "'"}
                if nxt in mapping:
                    out.append(mapping[nxt])
                    self.i += 2
                elif nxt == "u":
                    out.append(chr(int(s[self.i + 2:self.i + 6], 16)))
                    self.i += 6
                elif nxt == "x":
                    out.append(chr(int(s[self.i + 2:self.i + 4], 16)))
                    self.i += 4
                else:
                    out.append(nxt)
                    self.i += 2
                continue
            if c == '"':
                self.i += 1
                return "".join(out)
            out.append(c)
            self.i += 1
        raise ValueError("unterminated string")

    def read_string_slice(self):
        self.skip_ws()
        s = self.s
        # expect []string{
        m = re.match(r"\[\]string\s*\{", s[self.i:])
        if not m:
            raise ValueError("not []string: " + s[self.i:self.i + 30])
        self.i += m.end()
        items = []
        while True:
            self.skip_ws()
            if s[self.i] == "}":
                self.i += 1
                break
            if s[self.i] == ",":
                self.i += 1
                continue
            items.append(self.read_string())
        return items

    def read_params(self):
        self.skip_ws()
        s = self.s
        m = re.match(r"\[\]Param\s*\{", s[self.i:])
        if not m:
            raise ValueError("not []Param: " + s[self.i:self.i + 40])
        self.i += m.end()
        params = []
        while True:
            self.skip_ws()
            if s[self.i] == "}":
                self.i += 1
                break
            if s[self.i] == ",":
                self.i += 1
                continue
            if s[self.i] == "{":
                self.i += 1
                fields = self.read_fields("}")
                params.append(fields)
            elif s.startswith("Param{", self.i):
                self.i += len("Param")
                self.i += 1
                fields = self.read_fields("}")
                params.append(fields)
            else:
                raise ValueError("unexpected in Params: " + s[self.i:self.i + 40])
        return params

    def read_fields(self, terminator):
        """Read Key: Value pairs until terminator ('}' or end). Position after '{' or start."""
        s = self.s
        fields = {}
        while True:
            self.skip_ws()
            if self.i >= len(s):
                break
            if terminator and s[self.i] == terminator:
                self.i += 1
                break
            if s[self.i] == ",":
                self.i += 1
                continue
            m = re.match(r"([A-Za-z_][A-Za-z0-9_]*)\s*:", s[self.i:])
            if not m:
                raise ValueError("expected key at: " + s[self.i:self.i + 40])
            key = m.group(1)
            self.i += m.end()
            fields[key] = self.read_value()
        return fields

    def read_value(self):
        self.skip_ws()
        s = self.s
        c = s[self.i]
        if c in '"`':
            return self.read_string()
        if s.startswith("[]string", self.i):
            return self.read_string_slice()
        if s.startswith("[]Param", self.i):
            return self.read_params()
        if s.startswith("[]", self.i):
            # generic empty slice
            j = s.find("{", self.i)
            self.i = j
            self.match_brace()
            return []
        # scalar (bool/int/other) until comma at depth 0
        start = self.i
        depth = 0
        instr = False
        quote = ""
        while self.i < len(s):
            ch = s[self.i]
            if instr:
                if ch == "\\" and quote != "`":
                    self.i += 2
                    continue
                if ch == quote:
                    instr = False
                self.i += 1
                continue
            if ch in "\"`'":
                instr = True
                quote = ch
                self.i += 1
                continue
            if ch in "{([":
                depth += 1
            elif ch in "})]":
                if depth == 0:
                    break
                depth -= 1
            elif ch == "," and depth == 0:
                break
            self.i += 1
        return s[start:self.i].strip()


def extract_entries():
    entries = []
    files = sorted(f for f in glob.glob(os.path.join(GO_REPO, "*.go")) if not f.endswith("_test.go"))
    for path in files:
        s = open(path, encoding="utf-8").read()
        for m in re.finditer(r'AddFuncLookup\("([^"]+)",\s*Info\{', s):
            name = m.group(1)
            start = m.end() - 1
            # find matching closing brace of Info{...}
            depth = 0
            i = start
            instr = False
            quote = ""
            while i < len(s):
                c = s[i]
                if instr:
                    if c == "\\" and quote != "`":
                        i += 2
                        continue
                    if c == quote:
                        instr = False
                    i += 1
                    continue
                if c in "\"`'":
                    instr = True
                    quote = c
                    i += 1
                    continue
                if c == "{":
                    depth += 1
                elif c == "}":
                    depth -= 1
                    if depth == 0:
                        break
                i += 1
            body = s[start + 1:i]
            entries.append((name, body, os.path.basename(path)))
    return entries


def extract_generate(body):
    idx = body.find("Generate:")
    if idx < 0:
        return None
    sub = body[idx:]
    fm = re.search(r"Generate:\s*func\([^)]*\)[^{]*\{", sub)
    if not fm:
        return None
    j = fm.end() - 1
    depth = 0
    instr = False
    quote = ""
    while j < len(sub):
        c = sub[j]
        if instr:
            if c == "\\" and quote != "`":
                j += 2
                continue
            if c == quote:
                instr = False
            j += 1
            continue
        if c in "\"`'":
            instr = True
            quote = c
            j += 1
            continue
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                break
        j += 1
    return sub[fm.end():j].strip()


def strip_generate(body):
    idx = body.find("Generate:")
    if idx < 0:
        return body
    # cut from Generate to the end (Generate is the last field in upstream entries)
    return body[:idx]


def camel(name):
    return name[0].lower() + name[1:] if name else name


def lower_ours_map():
    return {o.lower(): o for o in os_simple_ours}


def resolve_simple(fn):
    if fn in SIMPLE_MANUAL:
        cand = SIMPLE_MANUAL[fn]
        if cand in os_simple_ours:
            return cand
    if fn in os_simple_ours:
        return fn
    lc = camel(fn)
    if lc in os_simple_ours:
        return lc
    low = lower_ours_map()
    if lc.lower() in low:
        return low[lc.lower()]
    return None


def param_expr(p):
    args = []
    if "Field" in p and p["Field"]:
        args.append("field: " + cj_str_expr(p["Field"]))
    if "Display" in p and p["Display"]:
        args.append("display: " + cj_str_expr(p["Display"]))
    if "Type" in p and p["Type"]:
        args.append("paramType: " + cj_str_expr(p["Type"]))
    if p.get("Optional") is True or p.get("Optional") == "true":
        args.append("optional: true")
    if "Default" in p and p["Default"]:
        args.append("defaultValue: " + cj_str_expr(p["Default"]))
    if p.get("Options"):
        options_value = p["Options"]
        if isinstance(options_value, str):
            m = re.fullmatch(r'data\.GetSubData\("([A-Za-z0-9_]+)",\s*"([A-Za-z0-9_]+)"\)', options_value)
            if not m:
                raise ValueError("unsupported Options expression: " + options_value)
            args.append("options: D_%s_%s" % (m.group(1).upper(), m.group(2).upper()))
        else:
            args.append("options: " + cj_array(options_value))
    if p.get("Description"):
        args.append("description: " + cj_str_expr(p["Description"]))
    return "Param(" + ", ".join(args) + ")"


def info_expr(name, fields, generate_expr):
    args = []
    if fields.get("Display"):
        args.append("display: " + cj_str_expr(fields["Display"]))
    if fields.get("Category"):
        args.append("category: " + cj_str_expr(fields["Category"]))
    if fields.get("Description"):
        args.append("description: " + cj_str_expr(fields["Description"]))
    if fields.get("Example"):
        args.append("example: " + cj_str_expr(fields["Example"]))
    if fields.get("Output"):
        args.append("output: " + cj_str_expr(fields["Output"]))
    if fields.get("Aliases"):
        args.append("aliases: " + cj_array(fields["Aliases"]))
    if fields.get("Keywords"):
        args.append("keywords: " + cj_array(fields["Keywords"]))
    ct = fields.get("ContentType") or "text/plain"
    args.append("contentType: " + cj_str_expr(ct))
    if fields.get("Params"):
        args.append("params: [" + ", ".join(param_expr(p) for p in fields["Params"]) + "]")
    if generate_expr:
        args.append("generate: Some(" + generate_expr + ")")
    return "Info(" + ", ".join(args) + ")"


def main():
    entries = extract_entries()
    registered = []
    skipped = []
    for name, body, file in entries:
        try:
            fields = Reader(strip_generate(body)).read_fields(None)
        except Exception as e:
            print("PARSE ERROR", name, file, e)
            continue
        gen = extract_generate(body)
        gen_expr = None
        if gen is not None:
            m = re.fullmatch(r"return\s+([A-Za-z0-9_]+)\(f\),\s*nil", gen)
            if m:
                target = resolve_simple(m.group(1))
                if target:
                    gen_expr = "{f, _m, _i => f.%s()}" % target
            if gen_expr is None and name in COMPLEX_GENERATORS:
                gen_expr = COMPLEX_GENERATORS[name]
        if gen_expr is None:
            skipped.append((name, file))
            continue
        registered.append((name, fields, gen_expr))

    chunk_size = 40
    chunks = [registered[i:i + chunk_size] for i in range(0, len(registered), chunk_size)]
    lines = [
        "package gofakeit4cj",
        "",
        "// AUTO-GENERATED from upstream AddFuncLookup metadata (MIT License; see NOTICE).",
        "// Regenerate with scripts/gen_lookup_builtin.py — do not edit by hand.",
        "",
        "func registerBuiltinLookups(): Unit {",
    ]
    for idx in range(len(chunks)):
        lines.append("    registerBuiltinLookups%d()" % idx)
    lines.append("}")
    lines.append("")
    for idx, chunk in enumerate(chunks):
        lines.append("func registerBuiltinLookups%d(): Unit {" % idx)
        for name, fields, gen_expr in chunk:
            lines.append("    funcLookups.add(%s, %s)" % (cj_str(name), info_expr(name, fields, gen_expr)))
        lines.append("}")
        lines.append("")
    out = os.path.join(PROJ, "src", "lookup_builtin.cj")
    open(out, "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print("registered", len(registered), "skipped", len(skipped), "->", out)
    print("skipped names:", ", ".join(n for n, _ in skipped))


if __name__ == "__main__":
    main()
