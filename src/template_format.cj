package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap

// Go fmt-style printf formatter for the template engine.

class TemplateFmtSpec {
    var minus: Bool = false
    var plus: Bool = false
    var sharp: Bool = false
    var space: Bool = false
    var zero: Bool = false
    var widthPresent: Bool = false
    var width: Int64 = 0
    var precPresent: Bool = false
    var precision: Int64 = 0

    init() {}
}

func templateRepeatChar(ch: Rune, count: Int64): String {
    let sb = StringBuilder()
    for (_ in 0..count) {
        sb.append(ch)
    }
    return sb.toString()
}

func templateBlankPadding(spec: TemplateFmtSpec): String {
    if (!spec.widthPresent) {
        return ""
    }
    if (spec.width <= 0) {
        return ""
    }
    return templateRepeatChar(r' ', spec.width)
}

func templatePadTextMode(text: String, spec: TemplateFmtSpec, allowZero: Bool): String {
    if (!spec.widthPresent) {
        return text
    }
    if (spec.width <= 0) {
        return text
    }
    let length = text.toRuneArray().size
    if (spec.width <= length) {
        return text
    }
    let padding = spec.width - length
    if (spec.minus) {
        return text + templateRepeatChar(r' ', padding)
    }
    var fill = r' '
    if (allowZero && spec.zero) {
        fill = r'0'
    }
    return templateRepeatChar(fill, padding) + text
}

func templatePadNumeric(affix: String, core: String, spec: TemplateFmtSpec, allowZero: Bool): String {
    if (!spec.widthPresent) {
        return affix + core
    }
    if (spec.width <= 0) {
        return affix + core
    }
    let length = Int64(affix.size + core.size)
    if (spec.width <= length) {
        return affix + core
    }
    let padding = spec.width - length
    if (spec.minus) {
        return affix + core + templateRepeatChar(r' ', padding)
    }
    if (allowZero && spec.zero) {
        return affix + templateRepeatChar(r'0', padding) + core
    }
    return templateRepeatChar(r' ', padding) + affix + core
}

func templateFormatBadVerb(verb: Rune, typeName: String, valueText: String): String {
    return "%!${verb}(${typeName}=${valueText})"
}

func templateFormatNil(verb: Rune, spec: TemplateFmtSpec): String {
    if (verb == r'v') {
        return templatePadTextMode("<nil>", spec, true)
    }
    return "%!${verb}(<nil>)"
}

func templateFormatBool(value: Bool, verb: Rune, spec: TemplateFmtSpec): String {
    var text = "false"
    if (value) {
        text = "true"
    }
    if (verb == r'v' || verb == r't') {
        return templatePadTextMode(text, spec, true)
    }
    return templateFormatBadVerb(verb, "bool", text)
}

func templateFormatString(text: String, verb: Rune, spec: TemplateFmtSpec): String {
    if (verb == r'v' && spec.sharp) {
        let cut = templateTruncateRunes(text, spec)
        return templatePadTextMode(templateQuoteString(cut, false), spec, true)
    }
    if (verb == r'v' || verb == r's') {
        let cut = templateTruncateRunes(text, spec)
        return templatePadTextMode(cut, spec, true)
    }
    if (verb == r'q') {
        let cut = templateTruncateRunes(text, spec)
        var useBackquote = false
        if (spec.sharp) {
            if (templateCanBackquote(cut)) {
                useBackquote = true
            }
        }
        var quoted = ""
        if (useBackquote) {
            quoted = "`" + cut + "`"
        } else {
            quoted = templateQuoteString(cut, spec.plus)
        }
        return templatePadTextMode(quoted, spec, true)
    }
    if (verb == r'x' || verb == r'X') {
        return templateFormatHexBytes(text.toArray(), verb == r'X', spec)
    }
    return templateFormatBadVerb(verb, "string", text)
}

func templateFormatBytes(bytes: Array<Byte>, verb: Rune, spec: TemplateFmtSpec): String {
    if (verb == r'x' || verb == r'X') {
        return templateFormatHexBytes(bytes, verb == r'X', spec)
    }
    if (verb == r'v') {
        return templateFormat(bytes)
    }
    return templateFormatBadVerb(verb, "[]uint8", templateFormat(bytes))
}

func templateGoTypeName(value: Any): String {
    match (value) {
        case _: String => return "string"
        case _: Bool => return "bool"
        case _: Int64 => return "int"
        case _: Int32 => return "int32"
        case _: Int16 => return "int16"
        case _: Int8 => return "int8"
        case _: UInt64 => return "uint64"
        case _: UInt32 => return "uint32"
        case _: UInt16 => return "uint16"
        case _: UInt8 => return "uint8"
        case _: Float64 => return "float64"
        case _: Float32 => return "float32"
        case _: Unit => return "<nil>"
        case _: Array<Int64> => return "[]int"
        case _: Array<String> => return "[]string"
        case _: Array<UInt64> => return "[]uint64"
        case _: Array<Float64> => return "[]float64"
        case _: Array<Float32> => return "[]float32"
        case _: Array<Byte> => return "[]uint8"
        case _: HashMap<String, Any> => return "map[string]interface {}"
        case _ => return "value"
    }
}

func templateFormatCompound(value: Any, verb: Rune): String {
    if (verb == r'v') {
        return templateFormat(value)
    }
    return templateFormatBadVerb(verb, templateGoTypeName(value), templateFormat(value))
}

func templateFormatVerb(value: Any, verb: Rune, spec: TemplateFmtSpec): String {
    if (verb == r'T') {
        return templatePadTextMode(templateTruncateRunes(templateGoTypeName(value), spec), spec, true)
    }
    match (value) {
        case text: String => return templateFormatString(text, verb, spec)
        case flag: Bool => return templateFormatBool(flag, verb, spec)
        case _: Unit => return templateFormatNil(verb, spec)
        case number: Int64 => return templateFormatSignedInteger(number, "int", verb, spec)
        case number: Int32 => return templateFormatSignedInteger(Int64(number), "int32", verb, spec)
        case number: Int16 => return templateFormatSignedInteger(Int64(number), "int16", verb, spec)
        case number: Int8 => return templateFormatSignedInteger(Int64(number), "int8", verb, spec)
        case number: UInt64 => return templateFormatUnsignedInteger(number, "uint64", verb, spec)
        case number: UInt32 => return templateFormatUnsignedInteger(UInt64(number), "uint32", verb, spec)
        case number: UInt16 => return templateFormatUnsignedInteger(UInt64(number), "uint16", verb, spec)
        case number: UInt8 => return templateFormatUnsignedInteger(UInt64(number), "uint8", verb, spec)
        case number: Float64 => return templateFormatFloat(number, 64, verb, spec)
        case number: Float32 => return templateFormatFloat(Float64(number), 32, verb, spec)
        case bytes: Array<Byte> => return templateFormatBytes(bytes, verb, spec)
        case _ => return templateFormatCompound(value, verb)
    }
}

func templateFormatStarInt(value: Any): ?Int64 {
    match (value) {
        case number: Int64 => return Some(number)
        case number: Int32 => return Some(Int64(number))
        case number: Int16 => return Some(Int64(number))
        case number: Int8 => return Some(Int64(number))
        case number: UInt64 =>
            if (number > UInt64(Int64.Max)) {
                return None
            }
            return Some(Int64(number))
        case number: UInt32 => return Some(Int64(number))
        case number: UInt16 => return Some(Int64(number))
        case number: UInt8 => return Some(Int64(number))
        case _ => return None
    }
}

func templateFormatExtraArg(value: Any): String {
    match (value) {
        case _: Unit => return "<nil>"
        case _ => return templateGoTypeName(value) + "=" + templateFormat(value)
    }
}

/// Formats arguments like Go's `fmt.Sprintf` for the template `printf` builtin.
///
/// @throws IllegalArgumentException when no arguments are supplied or the format is not a string
func templateFormatPrintf(args: Array<Any>): String {
    if (args.size == 0) {
        throw IllegalArgumentException("template: wrong number of args for printf: want at least 1 got 0")
    }
    let format = templateRequireString(args[0], "printf", 0)
    let runes = format.toRuneArray()
    let sb = StringBuilder()
    var argIndex: Int64 = 1
    var i: Int64 = 0
    while (i < runes.size) {
        if (runes[i] != r'%') {
            sb.append(runes[i])
            i++
            continue
        }
        if (i + 1 >= runes.size) {
            sb.append("%!(NOVERB)")
            i++
            continue
        }
        let spec = TemplateFmtSpec()
        var j = i + 1
        while (j < runes.size) {
            let flag = runes[j]
            if (flag == r'-') {
                spec.minus = true
            } else if (flag == r'+') {
                spec.plus = true
            } else if (flag == r'#') {
                spec.sharp = true
            } else if (flag == r' ') {
                spec.space = true
            } else if (flag == r'0') {
                spec.zero = true
            } else {
                break
            }
            j++
        }
        if (j < runes.size && runes[j] == r'*') {
            j++
            if (argIndex < args.size) {
                let widthValue = args[argIndex]
                argIndex++
                match (templateFormatStarInt(widthValue)) {
                    case Some(value) =>
                        spec.widthPresent = true
                        if (value < 0) {
                            spec.minus = true
                            spec.width = -value
                        } else {
                            spec.width = value
                        }
                    case None => sb.append("%!(BADWIDTH)")
                }
            } else {
                sb.append("%!(BADWIDTH)")
            }
        } else {
            var width: Int64 = 0
            var hasWidth = false
            while (j < runes.size && runes[j] >= r'0' && runes[j] <= r'9') {
                width = width * 10 + Int64(UInt32(runes[j]) - UInt32(r'0'))
                hasWidth = true
                j++
            }
            if (hasWidth) {
                spec.widthPresent = true
                spec.width = width
            }
        }
        if (j < runes.size && runes[j] == r'.') {
            j++
            spec.precPresent = true
            if (j < runes.size && runes[j] == r'*') {
                j++
                if (argIndex < args.size) {
                    let precisionValue = args[argIndex]
                    argIndex++
                    match (templateFormatStarInt(precisionValue)) {
                        case Some(value) =>
                            if (value < 0) {
                                spec.precPresent = false
                                sb.append("%!(BADPREC)")
                            } else {
                                spec.precision = value
                            }
                        case None =>
                            spec.precPresent = false
                            sb.append("%!(BADPREC)")
                    }
                } else {
                    spec.precPresent = false
                    sb.append("%!(BADPREC)")
                }
            } else {
                var precision: Int64 = 0
                while (j < runes.size && runes[j] >= r'0' && runes[j] <= r'9') {
                    precision = precision * 10 + Int64(UInt32(runes[j]) - UInt32(r'0'))
                    j++
                }
                spec.precision = precision
            }
        }
        if (j >= runes.size) {
            sb.append("%!(NOVERB)")
            break
        }
        let verb = runes[j]
        i = j + 1
        if (verb == r'%') {
            sb.append(r'%')
            continue
        }
        if (argIndex >= args.size) {
            sb.append("%!${verb}(MISSING)")
            continue
        }
        let value = args[argIndex]
        argIndex++
        sb.append(templateFormatVerb(value, verb, spec))
    }
    if (argIndex < args.size) {
        sb.append("%!(EXTRA ")
        var first = true
        while (argIndex < args.size) {
            if (!first) {
                sb.append(", ")
            }
            let value = args[argIndex]
            argIndex++
            sb.append(templateFormatExtraArg(value))
            first = false
        }
        sb.append(")")
    }
    return sb.toString()
}
