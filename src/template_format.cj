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

let TEMPLATE_FMT_MAX_WIDTH: Int64 = 1000000

// Parses ASCII decimal digits in runes[start..end), mirroring Go fmt's parsenum.
func templateParseRunesNumber(runes: Array<Rune>, start: Int64, end: Int64): (Int64, Bool, Int64) {
    if (start >= end) {
        return (0, false, end)
    }
    var value: Int64 = 0
    var isnum = false
    var pos = start
    while (pos < end && runes[pos] >= r'0' && runes[pos] <= r'9') {
        if (value > TEMPLATE_FMT_MAX_WIDTH) {
            return (0, false, end)
        }
        value = value * 10 + Int64(UInt32(runes[pos]) - UInt32(r'0'))
        isnum = true
        pos++
    }
    return (value, isnum, pos)
}

// Parses a bracketed argument number at runes[start] == '['. Returns the
// zero-based index, consumed rune count and whether the number is valid.
func templateFormatParseArgNumber(runes: Array<Rune>, start: Int64): (Int64, Int64, Bool) {
    if (runes.size - start < 3) {
        return (0, 1, false)
    }
    var i = start + 1
    while (i < runes.size) {
        if (runes[i] == r']') {
            let (value, ok, newi) = templateParseRunesNumber(runes, start + 1, i)
            if (!ok || i != newi) {
                return (0, i - start + 1, false)
            }
            return (value - 1, i - start + 1, true)
        }
        i++
    }
    return (0, 1, false)
}

// Reads an optional [n] argument index at pos. Returns the selected args index,
// the next rune position, whether index syntax was found, and whether it is valid.
func templateFormatArgNumber(runes: Array<Rune>, pos: Int64, currentArg: Int64, argCount: Int64): (Int64, Int64, Bool, Bool) {
    if (pos >= runes.size || runes[pos] != r'[') {
        return (currentArg, pos, false, true)
    }
    let (index, width, ok) = templateFormatParseArgNumber(runes, pos)
    if (ok && index >= 0 && index < argCount) {
        return (index + 1, pos + width, true, true)
    }
    return (currentArg, pos + width, ok, false)
}

func templateFormatStarInt(value: Any): ?Int64 {
    var number: Int64 = 0
    match (value) {
        case item: Int64 => number = item
        case item: Int32 => number = Int64(item)
        case item: Int16 => number = Int64(item)
        case item: Int8 => number = Int64(item)
        case item: UInt64 =>
            if (item > UInt64(Int64.Max)) {
                return None
            }
            number = Int64(item)
        case item: UInt32 => number = Int64(item)
        case item: UInt16 => number = Int64(item)
        case item: UInt8 => number = Int64(item)
        case _ => return None
    }
    if (number > TEMPLATE_FMT_MAX_WIDTH || number < -TEMPLATE_FMT_MAX_WIDTH) {
        return None
    }
    return Some(number)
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
    let argCount = args.size - 1
    var argIndex: Int64 = 1
    var reordered = false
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
        var goodArgNum = true
        var afterIndex = false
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
        if (j < runes.size && runes[j] == r'[') {
            reordered = true
        }
        let (arg0, pos0, found0, valid0) = templateFormatArgNumber(runes, j, argIndex, argCount)
        if (!valid0) {
            goodArgNum = false
        }
        argIndex = arg0
        j = pos0
        afterIndex = found0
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
                            spec.zero = false
                            spec.width = -value
                        } else {
                            spec.width = value
                        }
                    case None => sb.append("%!(BADWIDTH)")
                }
            } else {
                sb.append("%!(BADWIDTH)")
            }
            afterIndex = false
        } else {
            let (width, hasWidth, nextPos) = templateParseRunesNumber(runes, j, runes.size)
            j = nextPos
            if (hasWidth) {
                spec.widthPresent = true
                spec.width = width
                if (afterIndex) {
                    goodArgNum = false
                }
            }
        }
        if (j < runes.size && runes[j] == r'.') {
            if (afterIndex) {
                goodArgNum = false
            }
            j++
            if (j < runes.size && runes[j] == r'[') {
                reordered = true
            }
            let (arg1, pos1, found1, valid1) = templateFormatArgNumber(runes, j, argIndex, argCount)
            if (!valid1) {
                goodArgNum = false
            }
            argIndex = arg1
            j = pos1
            afterIndex = found1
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
                                spec.precPresent = true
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
                afterIndex = false
            } else {
                spec.precPresent = true
                let (precision, _, nextPos2) = templateParseRunesNumber(runes, j, runes.size)
                spec.precision = precision
                j = nextPos2
            }
        }
        if (!afterIndex) {
            if (j < runes.size && runes[j] == r'[') {
                reordered = true
            }
            let (arg2, pos2, _, valid2) = templateFormatArgNumber(runes, j, argIndex, argCount)
            if (!valid2) {
                goodArgNum = false
            }
            argIndex = arg2
            j = pos2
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
        if (!goodArgNum) {
            sb.append("%!${verb}(BADINDEX)")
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
    if (!reordered && argIndex < args.size) {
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
