package gofakeit4cj

import std.collection.ArrayList

// Go fmt quoting and hexadecimal byte helpers for the template printf builtin.

func templateHexDigit(value: Int64, upper: Bool): Rune {
    if (value < 10) {
        return Rune(UInt32(value) + UInt32(r'0'))
    }
    if (upper) {
        return Rune(UInt32(value - 10) + UInt32(r'A'))
    }
    return Rune(UInt32(value - 10) + UInt32(r'a'))
}

func templateHexFixed(value: UInt64, width: Int64, upper: Bool): String {
    let buf = ArrayList<Rune>()
    var current = value
    if (current == 0) {
        buf.add(r'0')
    } else {
        while (current > 0) {
            buf.add(templateHexDigit(Int64(current & 0xFu64), upper))
            current = current >> 4
        }
    }
    while (Int64(buf.size) < width) {
        buf.add(r'0')
    }
    let sb = StringBuilder()
    var i = buf.size
    while (i > 0) {
        i--
        sb.append(buf[i])
    }
    return sb.toString()
}

func templateGoPrintable(c: Rune): Bool {
    let code = Int64(UInt32(c))
    if (code >= 0x20 && code <= 0x7E) {
        return true
    }
    if (code < 0xA0) {
        return false
    }
    return templateJsPrintable(c)
}

func templateAppendQuotedRune(sb: StringBuilder, c: Rune, quoteChar: Rune, asciiOnly: Bool): Unit {
    if (c == quoteChar || c == r'\\') {
        sb.append(r'\\')
        sb.append(c)
        return
    }
    let code = Int64(UInt32(c))
    if (asciiOnly) {
        if (code < 0x80) {
            if (templateGoPrintable(c)) {
                sb.append(c)
                return
            }
        }
    } else if (templateGoPrintable(c)) {
        sb.append(c)
        return
    }
    if (code == 7) {
        sb.append("\\a")
    } else if (code == 8) {
        sb.append("\\b")
    } else if (code == 12) {
        sb.append("\\f")
    } else if (code == 10) {
        sb.append("\\n")
    } else if (code == 13) {
        sb.append("\\r")
    } else if (code == 9) {
        sb.append("\\t")
    } else if (code == 11) {
        sb.append("\\v")
    } else if (code < 0x20 || code == 0x7F) {
        sb.append("\\x")
        sb.append(templateHexFixed(UInt64(code), 2, false))
    } else if (code < 0x10000) {
        sb.append("\\u")
        sb.append(templateHexFixed(UInt64(code), 4, false))
    } else {
        sb.append("\\U")
        sb.append(templateHexFixed(UInt64(code), 8, false))
    }
}

func templateQuoteString(text: String, asciiOnly: Bool): String {
    let sb = StringBuilder()
    sb.append(r'"')
    for (c in text.runes()) {
        templateAppendQuotedRune(sb, c, r'"', asciiOnly)
    }
    sb.append(r'"')
    return sb.toString()
}

func templateQuote(text: String): String {
    return templateQuoteString(text, false)
}

func templateRuneFromBits(rawBits: UInt64): Rune {
    if (rawBits > 0x10FFFFu64) {
        return Rune(UInt32(0xFFFD))
    }
    if (rawBits >= 0xD800u64 && rawBits <= 0xDFFFu64) {
        return Rune(UInt32(0xFFFD))
    }
    return Rune(UInt32(rawBits))
}

func templateQuoteRune(rawBits: UInt64, asciiOnly: Bool): String {
    let sb = StringBuilder()
    sb.append(r'\'')
    templateAppendQuotedRune(sb, templateRuneFromBits(rawBits), r'\'', asciiOnly)
    sb.append(r'\'')
    return sb.toString()
}

func templateCanBackquote(text: String): Bool {
    for (c in text.runes()) {
        let code = Int64(UInt32(c))
        if (code == 0xFEFF) {
            return false
        }
        if (c == r'`' || code == 0x7F) {
            return false
        }
        if (code < 0x20 && c != r'\t') {
            return false
        }
    }
    return true
}

func templateTruncateRunes(text: String, spec: TemplateFmtSpec): String {
    if (!spec.precPresent) {
        return text
    }
    if (spec.precision <= 0) {
        return ""
    }
    let sb = StringBuilder()
    var count: Int64 = 0
    for (c in text.runes()) {
        if (count >= spec.precision) {
            break
        }
        sb.append(c)
        count++
    }
    return sb.toString()
}

func templateFormatHexBytes(bytes: Array<Byte>, upper: Bool, spec: TemplateFmtSpec): String {
    var length = bytes.size
    if (spec.precPresent && spec.precision < length) {
        length = spec.precision
    }
    if (length <= 0) {
        return templatePadTextMode("", spec, true)
    }
    var prefix = ""
    if (spec.sharp) {
        if (upper) {
            prefix = "0X"
        } else {
            prefix = "0x"
        }
    }
    let sb = StringBuilder()
    if (spec.sharp) {
        sb.append(prefix)
    }
    for (i in 0..length) {
        if (spec.space && i > 0) {
            sb.append(r' ')
            if (spec.sharp) {
                sb.append(prefix)
            }
        }
        let b = Int64(UInt32(bytes[i]))
        sb.append(templateHexDigit(b / 16, upper))
        sb.append(templateHexDigit(b % 16, upper))
    }
    return templatePadTextMode(sb.toString(), spec, true)
}
