package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.unicode.UnicodeRuneExtension

// Built-in Go text/template functions: comparisons, logical operators, len,
// index, slice, print/printf/println and html/js/urlquery escaping.

let TEMPLATE_HEX_DIGITS: Array<String> = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D", "E", "F"]

func templateIsNilValue(value: Any): Bool {
    match (value) {
        case _: Unit => return true
        case _ => return false
    }
}

func templateIsStringValue(value: Any): Bool {
    match (value) {
        case _: String => return true
        case _ => return false
    }
}

func templateNumericCategory(value: Any): Int64 {
    match (value) {
        case _: Int64 => return 1
        case _: Int32 => return 1
        case _: Int16 => return 1
        case _: Int8 => return 1
        case _: UInt64 => return 1
        case _: UInt32 => return 1
        case _: UInt16 => return 1
        case _: UInt8 => return 1
        case _: Float64 => return 2
        case _: Float32 => return 2
        case _ => return 0
    }
}

/// Compares two template values for equality.
///
/// @throws IllegalArgumentException when the values have incompatible types
func templateEqual(left: Any, right: Any): Bool {
    let leftNil = templateIsNilValue(left)
    let rightNil = templateIsNilValue(right)
    if (leftNil || rightNil) {
        return leftNil && rightNil
    }
    match (left) {
        case leftText: String =>
            match (right) {
                case rightText: String => return leftText == rightText
                case _ => ()
            }
        case leftFlag: Bool =>
            match (right) {
                case rightFlag: Bool => return leftFlag == rightFlag
                case _ => ()
            }
        case _ => ()
    }
    let leftCategory = templateNumericCategory(left)
    let rightCategory = templateNumericCategory(right)
    if (leftCategory == 0 || leftCategory != rightCategory) {
        throw IllegalArgumentException("template: incompatible types for comparison")
    }
    let leftNumber = templateToFloat(left)
    let rightNumber = templateToFloat(right)
    return !(leftNumber < rightNumber) && !(rightNumber < leftNumber)
}

/// Orders two template values; returns negative, zero or positive.
///
/// @throws IllegalArgumentException when the values cannot be ordered
func templateCompare(left: Any, right: Any): Int64 {
    match (left) {
        case leftText: String =>
            match (right) {
                case rightText: String =>
                    if (leftText < rightText) {
                        return -1
                    }
                    if (leftText > rightText) {
                        return 1
                    }
                    return 0
                case _ => ()
            }
        case _ => ()
    }
    let leftCategory = templateNumericCategory(left)
    let rightCategory = templateNumericCategory(right)
    if (leftCategory == 0 || leftCategory != rightCategory) {
        throw IllegalArgumentException("template: incompatible types for comparison")
    }
    let leftNumber = templateToFloat(left)
    let rightNumber = templateToFloat(right)
    if (leftNumber < rightNumber) {
        return -1
    }
    if (leftNumber > rightNumber) {
        return 1
    }
    return 0
}

/// Returns the length of a string, array or map value.
///
/// @throws IllegalArgumentException when the value has no length
func templateLen(value: Any): Int64 {
    match (value) {
        case text: String => return Int64(text.size)
        case map: HashMap<String, Any> => return map.size
        case _ => ()
    }
    match (templateArrayItems(value)) {
        case Some(items) => return Int64(items.size)
        case None => throw IllegalArgumentException("template: len of unsupported type")
    }
}

/// Indexes an array or map value.
///
/// @throws IllegalArgumentException when the collection or index is invalid
func templateIndexValue(base: Any, index: Any): Any {
    match (base) {
        case map: HashMap<String, Any> =>
            let key = templateRequireString(index, "index", 1)
            match (map.get(key)) {
                case Some(value) => return value
                case None => return ()
            }
        case _ => ()
    }
    match (templateArrayItems(base)) {
        case Some(items) =>
            let position = templateRequireInt(index, "index")
            if (position < 0 || position >= items.size) {
                throw IllegalArgumentException("template: index out of range")
            }
            return items[position]
        case None => throw IllegalArgumentException("template: can't index item of this type")
    }
}

func templatePrintValues(args: Array<Any>, newline: Bool): String {
    let sb = StringBuilder()
    var previousString = false
    for (i in 0..args.size) {
        let currentString = templateIsStringValue(args[i])
        if (i > 0) {
            if (newline || (!previousString && !currentString)) {
                sb.append(" ")
            }
        }
        sb.append(templateFormat(args[i]))
        previousString = currentString
    }
    if (newline) {
        sb.append("\n")
    }
    return sb.toString()
}

/// @throws IllegalArgumentException when the argument count is below [minimum]
func templateRequireMinArgs(name: String, args: Array<Any>, minimum: Int64): Unit {
    if (args.size < minimum) {
        throw IllegalArgumentException("template: wrong number of args for ${name}: want at least ${minimum} got ${args.size}")
    }
}

/// @throws IllegalArgumentException when the argument count differs from [expected]
func templateRequireExactArgs(name: String, args: Array<Any>, expected: Int64): Unit {
    if (args.size != expected) {
        throw IllegalArgumentException("template: wrong number of args for ${name}: want ${expected} got ${args.size}")
    }
}

/// Escapes text like Go `template.HTMLEscapeString`.
func templateHtmlEscape(text: String): String {
    let sb = StringBuilder()
    for (c in text.runes()) {
        if (c == Rune(UInt32(0))) {
            sb.append(Rune(UInt32(0xFFFD)))
        } else if (c == r'"') {
            sb.append("&#34;")
        } else if (c == r'\'') {
            sb.append("&#39;")
        } else if (c == r'&') {
            sb.append("&amp;")
        } else if (c == r'<') {
            sb.append("&lt;")
        } else if (c == r'>') {
            sb.append("&gt;")
        } else {
            sb.append(c)
        }
    }
    return sb.toString()
}

func templateUnicodeEscape(code: Int64): String {
    var value = code
    var hex = ""
    if (value == 0) {
        hex = "0"
    } else {
        while (value > 0) {
            hex = TEMPLATE_HEX_DIGITS[value % 16] + hex
            value = value / 16
        }
    }
    while (hex.size < 4) {
        hex = "0" + hex
    }
    return "\\u" + hex
}

func templateJsPrintable(c: Rune): Bool {
    let code = Int64(UInt32(c))
    if (code <= 0x9F) {
        return false
    }
    if (c.isWhiteSpace()) {
        return false
    }
    if (code == 0xAD) {
        return false
    }
    if (code >= 0x200B && code <= 0x200F) {
        return false
    }
    if (code >= 0x202A && code <= 0x202E) {
        return false
    }
    if (code >= 0x2060 && code <= 0x206F) {
        return false
    }
    if (code == 0xFEFF) {
        return false
    }
    if (code >= 0xFFF9 && code <= 0xFFFB) {
        return false
    }
    if (code >= 0xE000 && code <= 0xF8FF) {
        return false
    }
    if (code >= 0xE0000 && code <= 0xE007F) {
        return false
    }
    if (code >= 0xF0000 && code <= 0xFFFFD) {
        return false
    }
    if (code >= 0x100000 && code <= 0x10FFFD) {
        return false
    }
    return true
}

/// Escapes text like Go `template.JSEscapeString` (byte-oriented ASCII plus non-printable Unicode).
func templateJsEscape(text: String): String {
    let sb = StringBuilder()
    for (c in text.runes()) {
        let code = Int64(UInt32(c))
        if (c == r'\\') {
            sb.append("\\\\")
        } else if (c == r'\'') {
            sb.append("\\'")
        } else if (c == r'"') {
            sb.append("\\\"")
        } else if (c == r'<') {
            sb.append("\\u003C")
        } else if (c == r'>') {
            sb.append("\\u003E")
        } else if (c == r'&') {
            sb.append("\\u0026")
        } else if (c == r'=') {
            sb.append("\\u003D")
        } else if (code < 0x20) {
            sb.append(templateUnicodeEscape(code))
        } else if (code < 0x80) {
            sb.append(c)
        } else if (templateJsPrintable(c)) {
            sb.append(c)
        } else {
            sb.append(templateUnicodeEscape(code))
        }
    }
    return sb.toString()
}

/// Escapes text like Go `url.QueryEscape`.
func templateUrlQueryEscape(text: String): String {
    let bytes = text.toArray()
    let sb = StringBuilder()
    for (b in bytes) {
        let code = Int64(b)
        if ((b >= b'A' && b <= b'Z') || (b >= b'a' && b <= b'z') || (b >= b'0' && b <= b'9') || b == b'-' || b == b'_' || b == b'.' || b == b'~') {
            sb.append(Rune(UInt32(b)))
        } else if (b == b' ') {
            sb.append("+")
        } else {
            sb.append("%")
            sb.append(TEMPLATE_HEX_DIGITS[code / 16])
            sb.append(TEMPLATE_HEX_DIGITS[code % 16])
        }
    }
    return sb.toString()
}

func templateSliceTypeName(value: Any): String {
    match (value) {
        case _: String => return "string"
        case _: Bool => return "bool"
        case _: Float64 => return "float64"
        case _: Float32 => return "float32"
        case _: HashMap<String, Any> => return "map"
        case _ => return "value"
    }
}

/// @throws IllegalArgumentException when [value] is not an integer, is nil, or exceeds Int64
func templateSliceIndex(value: Any): Int64 {
    match (value) {
        case number: Int64 => return number
        case number: Int32 => return Int64(number)
        case number: Int16 => return Int64(number)
        case number: Int8 => return Int64(number)
        case number: UInt64 =>
            if (number > UInt64(Int64.Max)) {
                throw IllegalArgumentException("template: index out of range: ${number}")
            }
            return Int64(number)
        case number: UInt32 => return Int64(number)
        case number: UInt16 => return Int64(number)
        case number: UInt8 => return Int64(number)
        case _: Unit => throw IllegalArgumentException("template: cannot index slice/array with nil")
        case _ => throw IllegalArgumentException("template: cannot index slice/array with type ${templateSliceTypeName(value)}")
    }
}

func templateSliceIndexArgs(args: Array<Any>): Array<Int64> {
    let indexes = ArrayList<Int64>()
    for (i in 1..args.size) {
        indexes.add(templateSliceIndex(args[i]))
    }
    return indexes.toArray()
}

/// @throws IllegalArgumentException when an index is out of range or the slice bounds are reversed
func templateSliceBounds(length: Int64, indexes: Array<Int64>): (Int64, Int64) {
    var low: Int64 = 0
    var high: Int64 = length
    var max: Int64 = length
    for (i in 0..indexes.size) {
        let value = indexes[i]
        if (value < 0 || value > length) {
            throw IllegalArgumentException("template: index out of range: ${value}")
        }
        if (i == 0) {
            low = value
        } else if (i == 1) {
            high = value
        } else {
            max = value
        }
    }
    if (low > high) {
        throw IllegalArgumentException("template: invalid slice index: ${low} > ${high}")
    }
    if (indexes.size == 3 && high > max) {
        throw IllegalArgumentException("template: invalid slice index: ${high} > ${max}")
    }
    return (low, high)
}

/// @throws IllegalArgumentException when the selected bytes are not valid UTF-8
func templateSliceText(text: String, low: Int64, high: Int64): String {
    let bytes = text.toArray()
    try {
        return String.fromUtf8(bytes[low..high])
    } catch (e: Exception) {
        throw IllegalArgumentException("template: slice result is not valid UTF-8")
    }
}

func templateSliceArray(items: Array<Any>, low: Int64, high: Int64): Array<Any> {
    let out = ArrayList<Any>()
    for (i in low..high) {
        out.add(items[i])
    }
    return out.toArray()
}

/// Implements the Go `slice` built-in: slices a string (byte indexes), array or slice.
///
/// @throws IllegalArgumentException when arguments or indexes are invalid
func templateSliceBuiltin(args: Array<Any>): Any {
    templateRequireMinArgs("slice", args, 1)
    let item = args[0]
    if (templateIsNilValue(item)) {
        throw IllegalArgumentException("template: slice of untyped nil")
    }
    if (args.size > 4) {
        throw IllegalArgumentException("template: too many slice indexes: ${args.size - 1}")
    }
    match (item) {
        case text: String =>
            if (args.size == 4) {
                throw IllegalArgumentException("template: cannot 3-index slice a string")
            }
            let indexes = templateSliceIndexArgs(args)
            let bounds = templateSliceBounds(Int64(text.size), indexes)
            return templateSliceText(text, bounds[0], bounds[1])
        case _ => ()
    }
    match (templateArrayItems(item)) {
        case Some(items) =>
            let indexes = templateSliceIndexArgs(args)
            let bounds = templateSliceBounds(Int64(items.size), indexes)
            return templateSliceArray(items, bounds[0], bounds[1])
        case None => throw IllegalArgumentException("template: can't slice item of type ${templateSliceTypeName(item)}")
    }
}

/// Dispatches Go text/template built-in functions; returns None for unknown names.
///
/// @throws IllegalArgumentException when a builtin receives invalid arguments
func templateBuiltinCall(name: String, args: Array<Any>): ?Any {
    if (name == "eq") {
        templateRequireMinArgs(name, args, 2)
        let first = args[0]
        for (i in 1..args.size) {
            if (templateEqual(first, args[i])) {
                return Some(true)
            }
        }
        return Some(false)
    }
    if (name == "ne") {
        templateRequireExactArgs(name, args, 2)
        return Some(!templateEqual(args[0], args[1]))
    }
    if (name == "lt") {
        templateRequireExactArgs(name, args, 2)
        return Some(templateCompare(args[0], args[1]) < 0)
    }
    if (name == "le") {
        templateRequireExactArgs(name, args, 2)
        return Some(templateCompare(args[0], args[1]) <= 0)
    }
    if (name == "gt") {
        templateRequireExactArgs(name, args, 2)
        return Some(templateCompare(args[0], args[1]) > 0)
    }
    if (name == "ge") {
        templateRequireExactArgs(name, args, 2)
        return Some(templateCompare(args[0], args[1]) >= 0)
    }
    if (name == "not") {
        templateRequireExactArgs(name, args, 1)
        return Some(!templateTruthy(args[0]))
    }
    if (name == "and") {
        templateRequireMinArgs(name, args, 1)
        for (i in 0..(args.size - 1)) {
            if (!templateTruthy(args[i])) {
                return Some(args[i])
            }
        }
        return Some(args[args.size - 1])
    }
    if (name == "or") {
        templateRequireMinArgs(name, args, 1)
        for (i in 0..(args.size - 1)) {
            if (templateTruthy(args[i])) {
                return Some(args[i])
            }
        }
        return Some(args[args.size - 1])
    }
    if (name == "len") {
        templateRequireExactArgs(name, args, 1)
        return Some(templateLen(args[0]))
    }
    if (name == "index") {
        templateRequireMinArgs(name, args, 2)
        var current = args[0]
        for (i in 1..args.size) {
            current = templateIndexValue(current, args[i])
        }
        return Some(current)
    }
    if (name == "slice") {
        return Some(templateSliceBuiltin(args))
    }
    if (name == "html") {
        return Some(templateHtmlEscape(templatePrintValues(args, false)))
    }
    if (name == "js") {
        return Some(templateJsEscape(templatePrintValues(args, false)))
    }
    if (name == "urlquery") {
        return Some(templateUrlQueryEscape(templatePrintValues(args, false)))
    }
    if (name == "print") {
        return Some(templatePrintValues(args, false))
    }
    if (name == "println") {
        return Some(templatePrintValues(args, true))
    }
    if (name == "printf") {
        return Some(templateFormatPrintf(args))
    }
    return None
}

func templateInvokeValue(fn: TemplateFunc, args: Array<Any>): Any {
    return fn(args)
}

/// Looks up and calls a template function: custom funcs, helpers, Faker methods, then builtins.
///
/// @throws IllegalArgumentException when the function is unknown or its arguments are invalid
func templateInvoke(state: TemplateEvalState, name: String, args: Array<Any>): Any {
    match (state.funcs.get(name)) {
        case Some(fn) => return templateInvokeValue(fn, args)
        case None => ()
    }
    match (templateHelperCall(name, args)) {
        case Some(value) => return value
        case None => ()
    }
    match (templateCallFaker(state.faker, name, args)) {
        case Some(value) => return value
        case None => ()
    }
    match (templateBuiltinCall(name, args)) {
        case Some(value) => return value
        case None => ()
    }
    throw IllegalArgumentException("template: function \"${name}\" not defined")
}
