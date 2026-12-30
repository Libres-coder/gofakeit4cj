macro package gofakeit4cj.macros

import std.ast.*

// Derive macro backing Faker.structFill/sliceFill. Apply @FakeFill to a class
// with public var fields; optional field annotations:
//   @FakeField["{firstname}"]  tag passed to the field type (or "skip"/"-")
//   @FakeSize["3"] / ["2,6"]   Array/ArrayList/HashMap size (fixed or range)
//   @FakeFormat["2006-01-02"]  DateTime parse layout (Go layout or Java pattern)

class MacroFakeType {
    let text: String
    let name: String
    let args: Array<MacroFakeType>

    init(text: String, name: String, args: Array<MacroFakeType>) {
        this.text = text
        this.name = name
        this.args = args
    }
}

class MacroFakeAnnotations {
    var tag: String = ""
    var sizeTag: String = ""
    var formatTag: String = ""
    var skip: Bool = false
}

class MacroFakeField {
    let name: String
    let typeText: String
    let tag: String
    let sizeTag: String
    let formatTag: String
    let skip: Bool

    init(name: String, typeText: String, tag: String, sizeTag: String, formatTag: String, skip: Bool) {
        this.name = name
        this.typeText = typeText
        this.tag = tag
        this.sizeTag = sizeTag
        this.formatTag = formatTag
        this.skip = skip
    }
}

func macroRunesToString(runes: Array<Rune>, from: Int64, to: Int64): String {
    let sb = StringBuilder()
    for (i in from..to) {
        sb.append(runes[i])
    }
    return sb.toString()
}

func macroShortName(name: String): String {
    let runes = name.toRuneArray()
    var last = -1
    for (i in 0..runes.size) {
        if (runes[i] == r'.') {
            last = i
        }
    }
    if (last < 0) {
        return name
    }
    return macroRunesToString(runes, last + 1, runes.size)
}

func macroQuote(value: String): String {
    let runes = value.toRuneArray()
    let sb = StringBuilder()
    sb.append("\"")
    for (c in runes) {
        if (c == r'\\') {
            sb.append("\\\\")
        } else if (c == r'"') {
            sb.append("\\\"")
        } else if (c == r'\n') {
            sb.append("\\n")
        } else if (c == r'\r') {
            sb.append("\\r")
        } else if (c == r'\t') {
            sb.append("\\t")
        } else {
            sb.append(c)
        }
    }
    sb.append("\"")
    return sb.toString()
}

func macroIsIdentChar(c: Rune): Bool {
    return (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z') || (c >= r'0' && c <= r'9') || c == r'_' || c == r'.'
}

func macroParseType(runes: Array<Rune>, pos: Int64): (MacroFakeType, Int64) {
    var i = pos
    if (i < runes.size && runes[i] == r'?') {
        let (inner, next) = macroParseType(runes, i + 1)
        return (MacroFakeType("?" + inner.text, "?", [inner]), next)
    }
    let nameSb = StringBuilder()
    while (i < runes.size && macroIsIdentChar(runes[i])) {
        nameSb.append(runes[i])
        i++
    }
    let fullName = nameSb.toString()
    let args = ArrayList<MacroFakeType>()
    var text = fullName
    if (i < runes.size && runes[i] == r'<') {
        i++
        let argsSb = StringBuilder()
        argsSb.append("<")
        var first = true
        while (i < runes.size) {
            let (arg, next) = macroParseType(runes, i)
            args.add(arg)
            if (!first) {
                argsSb.append(",")
            }
            argsSb.append(arg.text)
            first = false
            i = next
            if (i < runes.size && runes[i] == r',') {
                i++
                continue
            }
            if (i < runes.size && runes[i] == r'>') {
                i++
                break
            }
            break
        }
        argsSb.append(">")
        text = fullName + argsSb.toString()
    }
    return (MacroFakeType(text, fullName, args.toArray()), i)
}

func macroFieldTokens(ts: Tokens): Array<Token> {
    let out = ArrayList<Token>()
    for (t in ts) {
        if (t.kind != TokenKind.NL) {
            out.add(t)
        }
    }
    return out.toArray()
}

func macroReadAnnotations(tokens: Array<Token>): (MacroFakeAnnotations, Int64) {
    let ann = MacroFakeAnnotations()
    var i = 0
    while (i < tokens.size && tokens[i].value == "@") {
        i++
        if (i < tokens.size && tokens[i].value == "!") {
            i++
        }
        if (i >= tokens.size) {
            break
        }
        let name = tokens[i].value
        i++
        var arg = ""
        if (i < tokens.size && tokens[i].value == "[") {
            let start = i + 1
            var depth = 1
            var j = start
            while (j < tokens.size) {
                if (tokens[j].value == "[") {
                    depth++
                } else if (tokens[j].value == "]") {
                    depth--
                    if (depth == 0) {
                        break
                    }
                }
                j++
            }
            for (k in start..j) {
                if (tokens[k].kind == TokenKind.STRING_LITERAL) {
                    arg = tokens[k].value
                    break
                }
            }
            if (j < tokens.size) {
                i = j + 1
            } else {
                i = j
            }
        }
        if (name == "FakeField") {
            ann.tag = arg
            if (arg == "skip" || arg == "-") {
                ann.skip = true
            }
        } else if (name == "FakeSize") {
            ann.sizeTag = arg
        } else if (name == "FakeFormat") {
            ann.formatTag = arg
        } else if (name == "FakeSkip") {
            ann.skip = true
        }
    }
    return (ann, i)
}

func macroParseField(decl: Decl): ?MacroFakeField {
    let tokens = macroFieldTokens(decl.toTokens())
    let (ann, afterAnn) = macroReadAnnotations(tokens)
    var i = afterAnn
    var isPublic = false
    while (i < tokens.size) {
        let value = tokens[i].value
        if (value == "public") {
            isPublic = true
            i++
            continue
        }
        if (value == "private" || value == "protected" || value == "open" || value == "override" || value == "mut" || value == "unsafe") {
            i++
            continue
        }
        break
    }
    if (i >= tokens.size || tokens[i].kind != TokenKind.VAR) {
        return None
    }
    i++
    if (!isPublic || i >= tokens.size) {
        return None
    }
    let fieldName = tokens[i].value
    i++
    if (i >= tokens.size || tokens[i].value != ":") {
        return None
    }
    i++
    let typeSb = StringBuilder()
    while (i < tokens.size && tokens[i].value != "=") {
        typeSb.append(tokens[i].value)
        i++
    }
    let typeText = typeSb.toString()
    if (typeText.size == 0) {
        return None
    }
    return Some(MacroFakeField(fieldName, typeText, ann.tag, ann.sizeTag, ann.formatTag, ann.skip))
}

func macroDateTimeExpr(tag: String, format: String): String {
    return "fakeTagDateTime(faker, ${macroQuote(tag)}, ${macroQuote(format)})"
}

func macroIsBuiltin(short: String): Bool {
    return short == "String" || short == "Int8" || short == "Int16" || short == "Int32" || short == "Int64" ||
        short == "UInt8" || short == "UInt16" || short == "UInt32" || short == "UInt64" || short == "Byte" ||
        short == "Float32" || short == "Float64" || short == "Bool" || short == "DateTime"
}

func macroBuiltinExpr(short: String, tag: String, format: String): String {
    let tagLiteral = macroQuote(tag)
    if (short == "DateTime") {
        return macroDateTimeExpr(tag, format)
    }
    if (short == "String") {
        return "fakeTagString(faker, ${tagLiteral})"
    }
    if (short == "Int8") {
        return "fakeTagInt8(faker, ${tagLiteral})"
    }
    if (short == "Int16") {
        return "fakeTagInt16(faker, ${tagLiteral})"
    }
    if (short == "Int32") {
        return "fakeTagInt32(faker, ${tagLiteral})"
    }
    if (short == "Int64") {
        return "fakeTagInt64(faker, ${tagLiteral})"
    }
    if (short == "UInt8" || short == "Byte") {
        return "fakeTagUInt8(faker, ${tagLiteral})"
    }
    if (short == "UInt16") {
        return "fakeTagUInt16(faker, ${tagLiteral})"
    }
    if (short == "UInt32") {
        return "fakeTagUInt32(faker, ${tagLiteral})"
    }
    if (short == "UInt64") {
        return "fakeTagUInt64(faker, ${tagLiteral})"
    }
    if (short == "Float32") {
        return "fakeTagFloat32(faker, ${tagLiteral})"
    }
    if (short == "Float64") {
        return "fakeTagFloat64(faker, ${tagLiteral})"
    }
    return "fakeTagBool(faker, ${tagLiteral})"
}

func macroDepthExpr(offset: Int64): String {
    if (offset <= 0) {
        return "depth"
    }
    return "depth + ${offset}"
}

// Generates an expression for a value used inside an array/list/map or as a class field when no existing field value is available.
func macroValueExpr(t: MacroFakeType, tag: String, format: String, depthOffset: Int64): String {
    let short = macroShortName(t.name)
    if (t.name == "?") {
        let inner = t.args[0]
        if (macroIsBuiltin(macroShortName(inner.name))) {
            return "Some(${macroValueExpr(inner, tag, format, depthOffset)})"
        }
        return "fakeFillOptionalValue<${inner.text}>(faker, None, { => ${inner.text}() }, ${macroDepthExpr(depthOffset)})"
    }
    if (macroIsBuiltin(short)) {
        return macroBuiltinExpr(short, tag, format)
    }
    if (short == "Array" && t.args.size == 1) {
        let elem = t.args[0]
        return "fakeBuildArray<${elem.text}>(fakeSizeFromTag(faker, \"\", 0), { => ${macroValueExpr(elem, tag, format, depthOffset + 1)} })"
    }
    if (short == "ArrayList" && t.args.size == 1) {
        let elem = t.args[0]
        return "fakeBuildList<${elem.text}>(fakeSizeFromTag(faker, \"\", 0), { => ${macroValueExpr(elem, tag, format, depthOffset + 1)} })"
    }
    if (short == "HashMap" && t.args.size == 2) {
        let key = t.args[0]
        let value = t.args[1]
        return "fakeBuildMap<${key.text}, ${value.text}>(fakeMapSizeFromTag(faker, \"\"), { => ${macroValueExpr(key, "", "", depthOffset + 1)} }, { => ${macroValueExpr(value, "", format, depthOffset + 1)} })"
    }
    if (tag.size > 0) {
        return "fakeTaggedValue<${t.text}>(faker, ${t.text}(), ${macroQuote(tag)}, ${macroDepthExpr(depthOffset)})"
    }
    return "fakeFillValue<${t.text}>(faker, ${t.text}(), ${macroDepthExpr(depthOffset)})"
}

func macroFieldExpr(field: MacroFakeField, t: MacroFakeType): String {
    let short = macroShortName(t.name)
    let fieldRef = "this.${field.name}"
    let tagLiteral = macroQuote(field.tag)
    let sizeLiteral = macroQuote(field.sizeTag)
    if (t.name == "?") {
        let inner = t.args[0]
        if (macroIsBuiltin(macroShortName(inner.name))) {
            return "Some(${macroBuiltinExpr(macroShortName(inner.name), field.tag, field.formatTag)})"
        }
        if (short == "?") {
            if (field.tag.size > 0) {
                return "fakeFillOptionalTaggedValue<${inner.text}>(faker, ${fieldRef}, ${tagLiteral}, depth + 1)"
            }
            return "fakeFillOptionalValue<${inner.text}>(faker, ${fieldRef}, { => ${inner.text}() }, depth + 1)"
        }
    }
    if (macroIsBuiltin(short)) {
        return macroBuiltinExpr(short, field.tag, field.formatTag)
    }
    if (short == "Array" && t.args.size == 1) {
        let elem = t.args[0]
        return "fakeBuildArray<${elem.text}>(fakeSizeFromTag(faker, ${sizeLiteral}, ${fieldRef}.size), { => ${macroValueExpr(elem, field.tag, field.formatTag, 2)} })"
    }
    if (short == "ArrayList" && t.args.size == 1) {
        let elem = t.args[0]
        return "fakeBuildList<${elem.text}>(fakeSizeFromTag(faker, ${sizeLiteral}, ${fieldRef}.size), { => ${macroValueExpr(elem, field.tag, field.formatTag, 2)} })"
    }
    if (short == "HashMap" && t.args.size == 2) {
        if (field.tag.size > 0) {
            return "fakeTaggedValue<${t.text}>(faker, ${fieldRef}, ${tagLiteral}, depth + 1)"
        }
        let key = t.args[0]
        let value = t.args[1]
        return "fakeBuildMap<${key.text}, ${value.text}>(fakeMapSizeFromTag(faker, ${sizeLiteral}), { => ${macroValueExpr(key, "", "", 2)} }, { => ${macroValueExpr(value, "", field.formatTag, 2)} })"
    }
    if (field.tag.size > 0) {
        return "fakeTaggedValue<${t.text}>(faker, ${fieldRef}, ${tagLiteral}, depth + 1)"
    }
    return "fakeFillValue<${t.text}>(faker, ${fieldRef}, depth + 1)"
}

/// Derives `FakeFillable` for a class with public `var` fields.
///
/// Fields may use `@FakeField["..."]`, `@FakeSkip`, `@FakeSize["..."]` and `@FakeFormat["..."]`.
public macro FakeFill(input: Tokens): Tokens {
    let cd = (parseDecl(input) as ClassDecl).getOrThrow()
    let className = cd.identifier.value
    let body = StringBuilder()
    for (decl in cd.body.decls) {
        match (macroParseField(decl)) {
            case Some(field) =>
                if (field.skip) {
                    continue
                }
                let runes = field.typeText.toRuneArray()
                let (t, consumed) = macroParseType(runes, 0)
                if (consumed != runes.size) {
                    throw IllegalArgumentException("unsupported @FakeFill field type ${field.typeText} on ${className}.${field.name}")
                }
                body.append("        this.${field.name} = ${macroFieldExpr(field, t)};\n")
            case None => ()
        }
    }
    let code = "extend ${className} <: FakeFillable {\n" +
        "    public func fakeFill(faker: Faker, depth: Int64): Unit {\n" +
        "        if (depth >= faker.recursiveDepth) {\n" +
        "            return\n" +
        "        }\n" +
        body.toString() +
        "    }\n" +
        "}\n"
    return input + cangjieLex("\n" + code)
}
