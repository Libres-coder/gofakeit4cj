package gofakeit4cj

import std.convert.Parsable
import std.math.RoundingMode
import std.math.numeric.Decimal

// Go fmt float formatting helpers for template printf, using decimal rounding.

func templateFloatIsNegative(value: Float64): Bool {
    if (value < 0.0) {
        return true
    }
    if (value == 0.0) {
        return value.toString().startsWith("-")
    }
    return false
}

func templatePadRightZeros(digits: String, length: Int64): String {
    let sb = StringBuilder()
    sb.append(digits)
    var count = Int64(digits.size)
    while (count < length) {
        sb.append(r'0')
        count++
    }
    return sb.toString()
}

func templateTrimRightZeros(digits: String): String {
    var end = digits.size
    while (end > 1 && digits[end - 1..end] == "0") {
        end--
    }
    return digits[0..end]
}

func templateDecimalDigitRun(text: String): String {
    let sb = StringBuilder()
    var started = false
    for (c in text.runes()) {
        if (c == r'.') {
            continue
        }
        if (!started && c == r'0') {
            continue
        }
        started = true
        sb.append(c)
    }
    return sb.toString()
}

func templateFloatSigDigits(absValue: Float64, significant: Int64): (String, Int64) {
    let rounded = Decimal(absValue).roundWithPrecision(significant, roundingMode: RoundingMode.HalfEven)
    let raw = rounded.toString()
    let allDigits = templateDecimalDigitRun(raw)
    let count = Int64(rounded.precision)
    let digits = allDigits[0..count]
    let exponent = count - 1 - Int64(rounded.scale)
    return (digits, exponent)
}

func templateSignedExponent(exponent: Int64): String {
    let sb = StringBuilder()
    var value = exponent
    if (value < 0) {
        sb.append(r'-')
        value = -value
    } else {
        sb.append(r'+')
    }
    let text = value.toString()
    if (text.size < 2) {
        sb.append(r'0')
    }
    sb.append(text)
    return sb.toString()
}

func templateFormatSciMantissa(digits: String, exponent: Int64, sharp: Bool, upper: Bool): String {
    let sb = StringBuilder()
    sb.append(digits[0..1])
    if (digits.size > 1) {
        sb.append(r'.')
        sb.append(digits[1..digits.size])
    } else if (sharp) {
        sb.append(r'.')
    }
    if (upper) {
        sb.append(r'E')
    } else {
        sb.append(r'e')
    }
    sb.append(templateSignedExponent(exponent))
    return sb.toString()
}

func templateFormatFixedMantissa(digits: String, exponent: Int64, sharp: Bool): String {
    let sb = StringBuilder()
    if (exponent < 0) {
        sb.append("0.")
        for (_ in 0..(-exponent - 1)) {
            sb.append(r'0')
        }
        sb.append(digits)
        return sb.toString()
    }
    let intDigits = exponent + 1
    let len = Int64(digits.size)
    if (len <= intDigits) {
        sb.append(digits)
        for (_ in 0..(intDigits - len)) {
            sb.append(r'0')
        }
        if (sharp) {
            sb.append(r'.')
        }
    } else {
        sb.append(digits[0..intDigits])
        sb.append(r'.')
        sb.append(digits[intDigits..len])
    }
    return sb.toString()
}

func templateFloatFixed(absValue: Float64, precision: Int64, sharp: Bool): String {
    let rounded = Decimal(absValue).reScale(Int32(precision), roundingMode: RoundingMode.HalfEven)
    var text = rounded.toString()
    if (sharp && !text.contains(".")) {
        text = text + "."
    }
    return text
}

func templateFloatScientific(absValue: Float64, precision: Int64, sharp: Bool, upper: Bool): String {
    let significant = precision + 1
    var digits = "0"
    var exponent: Int64 = 0
    if (absValue != 0.0) {
        let pair = templateFloatSigDigits(absValue, significant)
        digits = pair[0]
        exponent = pair[1]
    }
    digits = templatePadRightZeros(digits, significant)
    return templateFormatSciMantissa(digits, exponent, sharp, upper)
}

func templateFloatShortestDigits(absValue: Float64, bitSize: Int64): (String, Int64) {
    var resultDigits = ""
    var resultExponent: Int64 = 0
    for (significant in 1..18) {
        let pair = templateFloatSigDigits(absValue, significant)
        let candidate = templateFormatSciMantissa(pair[0], pair[1], false, false)
        let parsed = Float64.parse(candidate)
        var matched = false
        if (bitSize == 32) {
            if (Float32(parsed) == Float32(absValue)) {
                matched = true
            }
        } else {
            if (parsed == absValue) {
                matched = true
            }
        }
        if (matched) {
            resultDigits = pair[0]
            resultExponent = pair[1]
            break
        }
    }
    return (resultDigits, resultExponent)
}

func templateFormatFloatGeneral(absValue: Float64, bitSize: Int64, precPresent: Bool, precision: Int64, sharp: Bool, upper: Bool): String {
    var digits = "0"
    var exponent: Int64 = 0
    var effectivePrecision = precision
    if (precPresent && effectivePrecision < 1) {
        effectivePrecision = 1
    }
    if (absValue != 0.0) {
        if (precPresent) {
            let pair = templateFloatSigDigits(absValue, effectivePrecision)
            digits = pair[0]
            exponent = pair[1]
            if (sharp) {
                digits = templatePadRightZeros(digits, effectivePrecision)
            } else {
                digits = templateTrimRightZeros(digits)
            }
        } else {
            let pair = templateFloatShortestDigits(absValue, bitSize)
            digits = pair[0]
            exponent = pair[1]
            if (sharp) {
                digits = templatePadRightZeros(digits, 6)
            }
        }
    } else if (sharp) {
        var target: Int64 = 6
        if (precPresent) {
            target = effectivePrecision
        }
        digits = templatePadRightZeros("0", target)
    }
    var threshold: Int64 = 6
    if (precPresent) {
        threshold = effectivePrecision
    }
    if (exponent < -4 || exponent >= threshold) {
        return templateFormatSciMantissa(digits, exponent, sharp, upper)
    }
    return templateFormatFixedMantissa(digits, exponent, sharp)
}

func templateFormatFloatDefault(value: Float64, bitSize: Int64): String {
    if (value.isNaN()) {
        return "NaN"
    }
    if (value.isInf()) {
        if (value < 0.0) {
            return "-Inf"
        }
        return "+Inf"
    }
    let negative = templateFloatIsNegative(value)
    var absValue = value
    if (negative) {
        absValue = -value
    }
    let text = templateFormatFloatGeneral(absValue, bitSize, false, 0, false, false)
    if (negative) {
        return "-" + text
    }
    return text
}

func templateFormatFloat(value: Float64, bitSize: Int64, verb: Rune, spec: TemplateFmtSpec): String {
    var actualVerb = verb
    var effectivePlus = spec.plus
    var effectiveSharp = spec.sharp
    if (verb == r'v') {
        actualVerb = r'g'
        effectivePlus = false
        effectiveSharp = false
    }
    var supported = false
    if (actualVerb == r'f' || actualVerb == r'F') {
        supported = true
    } else if (actualVerb == r'e' || actualVerb == r'E') {
        supported = true
    } else if (actualVerb == r'g' || actualVerb == r'G') {
        supported = true
    }
    if (!supported) {
        var goType = "float64"
        if (bitSize == 32) {
            goType = "float32"
        }
        return templateFormatBadVerb(verb, goType, templateFormatFloatDefault(value, bitSize))
    }
    if (value.isNaN()) {
        var text = "NaN"
        if (effectivePlus) {
            text = "+NaN"
        } else if (spec.space) {
            text = " NaN"
        }
        return templatePadNumeric("", text, spec, false)
    }
    if (value.isInf()) {
        var text = "+Inf"
        if (value < 0.0) {
            text = "-Inf"
        } else if (spec.space && !effectivePlus) {
            text = " Inf"
        }
        return templatePadNumeric("", text, spec, false)
    }
    let negative = templateFloatIsNegative(value)
    var sign = ""
    if (negative) {
        sign = "-"
    } else if (effectivePlus) {
        sign = "+"
    } else if (spec.space) {
        sign = " "
    }
    var absValue = value
    if (negative) {
        absValue = -value
    }
    var core = ""
    if (actualVerb == r'f' || actualVerb == r'F') {
        var precision: Int64 = 6
        if (spec.precPresent) {
            precision = spec.precision
        }
        core = templateFloatFixed(absValue, precision, effectiveSharp)
    } else if (actualVerb == r'e' || actualVerb == r'E') {
        var precision: Int64 = 6
        if (spec.precPresent) {
            precision = spec.precision
        }
        core = templateFloatScientific(absValue, precision, effectiveSharp, actualVerb == r'E')
    } else {
        core = templateFormatFloatGeneral(absValue, bitSize, spec.precPresent, spec.precision, effectiveSharp, actualVerb == r'G')
    }
    return templatePadNumeric(sign, core, spec, true)
}
