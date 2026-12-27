# -*- coding: utf-8 -*-
"""Parse the Go data tables in gofakeit/data/*.go into a JSON snapshot."""
import json
import os
import re
import sys

DATA_DIR = sys.argv[1]
OUT = sys.argv[2]


class Lexer:
    def __init__(self, src):
        self.s = src
        self.i = 0
        self.n = len(src)

    def skip_ws(self):
        while self.i < self.n:
            c = self.s[self.i]
            if c in " \t\r\n":
                self.i += 1
            elif self.s.startswith("//", self.i):
                j = self.s.find("\n", self.i)
                self.i = self.n if j < 0 else j + 1
            elif self.s.startswith("/*", self.i):
                j = self.s.find("*/", self.i + 2)
                self.i = self.n if j < 0 else j + 2
            else:
                break

    def peek(self):
        self.skip_ws()
        return self.s[self.i] if self.i < self.n else ""

    def next_tok(self):
        self.skip_ws()
        if self.i >= self.n:
            return ("eof", "")
        c = self.s[self.i]
        if c == '"':
            return ("str", self.read_string())
        if c == "`":
            j = self.s.find("`", self.i + 1)
            v = self.s[self.i + 1:j]
            self.i = j + 1
            return ("str", v)
        if c in "{}[]:,()*":
            self.i += 1
            return ("punct", c)
        m = re.match(r"[A-Za-z_][A-Za-z0-9_.]*", self.s[self.i:])
        if m:
            self.i += m.end()
            return ("ident", m.group(0))
        m = re.match(r"-?[0-9]+(\.[0-9]+)?", self.s[self.i:])
        if m:
            self.i += m.end()
            return ("num", m.group(0))
        self.i += 1
        return ("punct", c)

    def read_string(self):
        self.i += 1  # opening quote
        out = []
        while self.i < self.n:
            c = self.s[self.i]
            if c == '"':
                self.i += 1
                return "".join(out)
            if c == "\\":
                e = self.s[self.i + 1]
                self.i += 2
                simple = {"a": "\a", "b": "\b", "f": "\f", "n": "\n", "r": "\r", "t": "\t", "v": "\v", "\\": "\\", '"': '"', "'": "'"}
                if e in simple:
                    out.append(simple[e])
                elif e == "x":
                    out.append(chr(int(self.s[self.i:self.i + 2], 16)))
                    self.i += 2
                elif e == "u":
                    out.append(chr(int(self.s[self.i:self.i + 4], 16)))
                    self.i += 4
                elif e == "U":
                    out.append(chr(int(self.s[self.i:self.i + 8], 16)))
                    self.i += 8
                elif e in "01234567":
                    out.append(chr(int(self.s[self.i - 1:self.i + 2], 8)))
                    self.i += 2
                else:
                    out.append(e)
            else:
                out.append(c)
                self.i += 1
        raise ValueError("unterminated string")


def parse_value(lx):
    """Parse one Go literal value (composite literal, string, ident, number)."""
    lx.skip_ws()
    t = lx.peek()
    if t == "{":
        return parse_brace(lx)
    if t == "[":
        # typed slice literal like []uint{...}
        parse_type_ref(lx)
        return parse_brace(lx)
    save = lx.i
    kind, val = lx.next_tok()
    if kind == "str":
        while lx.peek() == "+":
            lx.next_tok()
            k2, v2 = lx.next_tok()
            if k2 == "str":
                val += v2
        return val
    if kind == "num":
        return int(val) if re.match(r"^-?[0-9]+$", val) else float(val)
    if kind == "ident":
        lx.skip_ws()
        nc = lx.peek()
        if nc == "{" or nc == "[" or (nc and re.match(r"[A-Za-z_]", nc) and val not in ("true", "false", "nil")):
            # typed composite literal: map[...]...{...} or StructType{...}
            lx.i = save
            parse_type_ref(lx)
            return parse_brace(lx)
        if val == "true":
            return True
        if val == "false":
            return False
        if val == "nil":
            return None
        return val
    raise ValueError(f"unexpected token {kind} {val!r} at {lx.i}")


def parse_brace(lx):
    lx.next_tok()  # '{'
    is_dict = None
    result = None
    items = []
    while True:
        c = lx.peek()
        if c == "}":
            lx.next_tok()
            break
        if is_dict is None:
            # lookahead: ident ':' means map entry
            save = lx.i
            k1, v1 = lx.next_tok()
            if k1 in ("ident", "str") and lx.peek() == ":":
                is_dict = True
            else:
                is_dict = False
            lx.i = save
            result = {} if is_dict else []
        if is_dict:
            k, key = lx.next_tok()
            key = key if k in ("str", "ident") else key
            if lx.peek() == ":":
                lx.next_tok()
                val = parse_value(lx)
                if isinstance(key, str):
                    result[key] = val
                else:
                    result[str(key)] = val
            else:
                # struct positional? unlikely
                pass
            if lx.peek() == ",":
                lx.next_tok()
        else:
            items.append(parse_value(lx))
            if lx.peek() == ",":
                lx.next_tok()
    return result if is_dict else items


def parse_type_ref(lx):
    """Skip a Go type expression like map[string][]string or []ISBNRule and stop at '{'."""
    while lx.peek() and lx.peek() != "{":
        lx.next_tok()


def top_level_var_positions(src):
    n = len(src); i = 0; depth = 0; pos = []
    while i < n:
        c = src[i]
        if src.startswith("//", i):
            j = src.find("\n", i); i = n if j < 0 else j + 1
        elif src.startswith("/*", i):
            j = src.find("*/", i + 2); i = n if j < 0 else j + 2
        elif c == '"':
            i += 1
            while i < n:
                if src[i] == "\\": i += 2; continue
                if src[i] == '"': i += 1; break
                i += 1
        elif c == "`":
            j = src.find("`", i + 1); i = n if j < 0 else j + 1
        elif c == "{": depth += 1; i += 1
        elif c == "}": depth -= 1; i += 1
        else:
            if depth == 0 and src.startswith("var ", i) and (i == 0 or not (src[i-1].isalnum() or src[i-1] == "_")):
                pos.append(i); i += 4
            else:
                i += 1
    return pos


def parse_file(path):
    src = open(path, encoding="utf-8", errors="replace").read()
    out = {}
    for p in top_level_var_positions(src):
        lx = Lexer(src); lx.i = p + 4
        m = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)", src[lx.i:])
        if not m:
            continue
        name = m.group(1); lx.i += m.end()
        nl = src.find("\n", lx.i); nl = lx.n if nl < 0 else nl
        eq = src.find("=", lx.i, nl)
        if eq < 0:
            continue
        lx.i = eq + 1
        if lx.peek() != "{":
            parse_type_ref(lx)
        try:
            out[name] = parse_value(lx)
        except Exception as e:
            print("  parse var", name, "failed:", e)
    return out


def main():
    all_data = {}
    per_file = {}
    for fn in sorted(os.listdir(DATA_DIR)):
        if not fn.endswith(".go") or fn.endswith("_test.go"):
            continue
        try:
            d = parse_file(os.path.join(DATA_DIR, fn))
            if d:
                per_file[fn] = {k: (len(v) if hasattr(v, "__len__") else type(v).__name__) for k, v in d.items()}
                all_data.update(d)
        except Exception as e:
            print("FAIL", fn, e)
    json.dump(all_data, open(OUT, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
    print("vars:", len(all_data), "->", OUT)
    for fn, d in per_file.items():
        print(fn, d)


if __name__ == "__main__":
    main()
