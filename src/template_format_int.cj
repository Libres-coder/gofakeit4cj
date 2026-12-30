package gofakeit4cj

import std.collection.ArrayList

// Go fmt integer, rune and Unicode formatting helpers for template printf.

func templateIntegerDigits(value: UInt64, base: Int64, upper: Bool): String {
    if (value == 0) {
        return "0"
    }
    let buf = ArrayList<Rune>()
    let divisor = UInt64(base)
    var current = value
    while (current > 0) {
        let remainder = current % divisor
        current = current / divisor
        buf.add(templateHexDigit(Int64(remainder), upper))
    }
    let sb = StringBuilder()
    var i = buf.size
    while (i > 0) {
        i--
        sb.append(buf[i])
    }
    return sb.toString()
}

func templateFormatSignedInteger(value: Int64, goType: String, verb: Rune, spec: TemplateFmtSpec): String {
    var negative = false
    var magnitude: UInt64 = 0
    if (value < 0) {
        negative = true
        magnitude = UInt64(-(value + 1)) + 1u64
    } else {
        magnitude = UInt64(value)
    }
    var rawBits = magnitude
    if (negative) {
        rawBits = UInt64.Max - magnitude + 1u64
    }
    return templateFormatInteger(negative, magnitude, rawBits, false, goType, verb, spec)
}

func templateFormatUnsignedInteger(value: UInt64, goType: String, verb: Rune, spec: TemplateFmtSpec): String {
    return templateFormatInteger(false, value, value, true, goType, verb, spec)
}

func templateFormatUnicodeCode(rawBits: UInt64, spec: TemplateFmtSpec): String {
    var digits: Int64 = 4
    if (spec.precPresent && spec.precision > 4) {
        digits = spec.precision
    }
    let sb = StringBuilder()
    sb.append("U+")
    sb.append(templateHexFixed(rawBits, digits, true))
    if (spec.sharp && rawBits <= 0x10FFFFu64) {
        if (!(rawBits >= 0xD800u64 && rawBits <= 0xDFFFu64)) {
            let rune = Rune(UInt32(rawBits))
            if (templateGoPrintable(rune)) {
                sb.append(" '")
                sb.append(rune)
                sb.append("'")
            }
        }
    }
    return templatePadTextMode(sb.toString(), spec, false)
}

func templateFormatInteger(negative: Bool, magnitude: UInt64, rawBits: UInt64, isUnsigned: Bool, goType: String, verb: Rune, spec: TemplateFmtSpec): String {
    if (verb == r'c') {
        let sb = StringBuilder()
        sb.append(templateRuneFromBits(rawBits))
        return templatePadTextMode(sb.toString(), spec, true)
    }
    if (verb == r'q') {
        return templatePadTextMode(templateQuoteRune(rawBits, spec.plus), spec, true)
    }
    if (verb == r'U') {
        return templateFormatUnicodeCode(rawBits, spec)
    }
    var base: Int64 = 10
    var upper = false
    var effectivePlus = spec.plus
    var effectiveSharp = spec.sharp
    if (verb == r'v') {
        effectivePlus = false
        if (isUnsigned) {
            if (spec.sharp) {
                base = 16
                effectiveSharp = true
            } else {
                effectiveSharp = false
            }
        } else {
            effectiveSharp = false
        }
    } else if (verb == r'd') {
        effectiveSharp = false
    } else if (verb == r'b') {
        base = 2
    } else if (verb == r'o' || verb == r'O') {
        base = 8
    } else if (verb == r'x') {
        base = 16
    } else if (verb == r'X') {
        base = 16
        upper = true
    } else {
        var defaultValue = magnitude.toString()
        if (negative) {
            defaultValue = "-" + defaultValue
        }
        return templateFormatBadVerb(verb, goType, defaultValue)
    }
    if (spec.precPresent && spec.precision == 0 && magnitude == 0) {
        return templateBlankPadding(spec)
    }
    var digits = templateIntegerDigits(magnitude, base, upper)
    let digitCount = Int64(digits.size)
    if (spec.precPresent && spec.precision > digitCount) {
        digits = templateRepeatChar(r'0', spec.precision - digitCount) + digits
    }
    var prefix = ""
    if (effectiveSharp) {
        if (base == 2) {
            prefix = "0b"
        } else if (base == 8) {
            if (!digits.startsWith("0")) {
                prefix = "0"
            }
        } else if (base == 16) {
            if (upper) {
                prefix = "0X"
            } else {
                prefix = "0x"
            }
        }
    }
    if (verb == r'O') {
        prefix = "0o" + prefix
    }
    var affix = prefix
    if (negative) {
        affix = "-" + affix
    } else if (effectivePlus) {
        affix = "+" + affix
    } else if (spec.space) {
        affix = " " + affix
    }
    return templatePadNumeric(affix, digits, spec, !spec.precPresent)
}
