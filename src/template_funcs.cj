package gofakeit4cj

import std.collection.ArrayList
import std.unicode.UnicodeRuneExtension

// Helper functions mirrored from upstream templateFuncMap: ToUpper, ToLower,
// IntRange, ToInt, ToFloat, ToString, ToDate and the Slice* constructors.

/// Converts ASCII and Unicode letters to upper case using per-rune simple mapping (like Go `strings.ToUpper`).
func templateUpperText(text: String): String {
    let sb = StringBuilder()
    for (c in text.runes()) {
        sb.append(c.toUpperCase())
    }
    return sb.toString()
}

/// Converts ASCII and Unicode letters to lower case using per-rune simple mapping (like Go `strings.ToLower`).
func templateLowerText(text: String): String {
    let sb = StringBuilder()
    for (c in text.runes()) {
        if (c == r'İ') {
            sb.append(r'i')
        } else {
            sb.append(c.toLowerCase())
        }
    }
    return sb.toString()
}

func templateRangeArray(start: Int64, end: Int64): Array<Int64> {
    let values = ArrayList<Int64>()
    if (start <= end) {
        for (value in start..=end) {
            values.add(value)
        }
    }
    return values.toArray()
}

func templateSliceStrings(name: String, args: Array<Any>): Array<String> {
    let out = Array<String>(args.size, repeat: "")
    for (i in 0..args.size) {
        out[i] = templateRequireString(args[i], name, i)
    }
    return out
}

func templateSliceInts(name: String, args: Array<Any>): Array<Int64> {
    let out = Array<Int64>(args.size, repeat: 0)
    for (i in 0..args.size) {
        out[i] = templateRequireInt(args[i], name)
    }
    return out
}

func templateSliceUInts(name: String, args: Array<Any>): Array<UInt64> {
    let out = Array<UInt64>(args.size, repeat: 0u64)
    for (i in 0..args.size) {
        out[i] = templateRequireUInt(args[i], name)
    }
    return out
}

func templateSliceFloat32s(name: String, args: Array<Any>): Array<Float32> {
    let out = Array<Float32>(args.size, repeat: 0.0)
    for (i in 0..args.size) {
        out[i] = Float32(templateRequireFloat(args[i], name))
    }
    return out
}

/// Dispatches helper functions from upstream `templateFuncMap`; returns None when unknown.
///
/// @throws IllegalArgumentException when helper arguments are missing or have the wrong type
func templateHelperCall(name: String, args: Array<Any>): ?Any {
    if (name == "ToUpper") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateUpperText(templateRequireString(args[0], name, 0)))
    }
    if (name == "ToLower") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateLowerText(templateRequireString(args[0], name, 0)))
    }
    if (name == "ToInt") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateToInt(args[0]))
    }
    if (name == "ToFloat") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateToFloat(args[0]))
    }
    if (name == "ToString") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateToString(args[0]))
    }
    if (name == "ToDate") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateToDate(templateRequireString(args[0], name, 0)))
    }
    if (name == "IntRange") {
        templateRequireExactArgs(name, args, 2)
        return Some(templateRangeArray(templateRequireInt(args[0], name), templateRequireInt(args[1], name)))
    }
    if (name == "SliceAny") {
        return Some(args.clone())
    }
    if (name == "SliceString") {
        return Some(templateSliceStrings(name, args))
    }
    if (name == "SliceInt") {
        return Some(templateSliceInts(name, args))
    }
    if (name == "SliceUInt") {
        return Some(templateSliceUInts(name, args))
    }
    if (name == "SliceF32") {
        return Some(templateSliceFloat32s(name, args))
    }
    return None
}
