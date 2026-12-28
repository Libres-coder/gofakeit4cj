package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.convert.Parsable
import std.sort.sort
import std.time.DateTime

// Helpers for the Go text/template subset used by Faker.template and
// Faker.markdown: value formatting, conversions, slices and string quoting.

func templateArrayItems(value: Any): ?Array<Any> {
    match (value) {
        case arr: Array<Any> => return Some(arr)
        case arr: Array<String> => return Some(templateBoxStrings(arr))
        case arr: Array<Int64> => return Some(templateBoxInts(arr))
        case arr: Array<Float64> => return Some(templateBoxFloat64s(arr))
        case arr: Array<Float32> => return Some(templateBoxFloat32s(arr))
        case arr: Array<UInt64> => return Some(templateBoxUInts(arr))
        case arr: Array<Byte> => return Some(templateBoxBytes(arr))
        case _ => return None
    }
}

func templateBoxStrings(values: Array<String>): Array<Any> {
    let out = ArrayList<Any>()
    for (value in values) {
        out.add(value)
    }
    return out.toArray()
}

func templateBoxInts(values: Array<Int64>): Array<Any> {
    let out = ArrayList<Any>()
    for (value in values) {
        out.add(value)
    }
    return out.toArray()
}

func templateBoxFloat64s(values: Array<Float64>): Array<Any> {
    let out = ArrayList<Any>()
    for (value in values) {
        out.add(value)
    }
    return out.toArray()
}

func templateBoxFloat32s(values: Array<Float32>): Array<Any> {
    let out = ArrayList<Any>()
    for (value in values) {
        out.add(value)
    }
    return out.toArray()
}

func templateBoxUInts(values: Array<UInt64>): Array<Any> {
    let out = ArrayList<Any>()
    for (value in values) {
        out.add(value)
    }
    return out.toArray()
}

func templateBoxBytes(values: Array<Byte>): Array<Any> {
    let out = ArrayList<Any>()
    for (value in values) {
        out.add(value)
    }
    return out.toArray()
}

func templateFormatArray(items: Array<Any>): String {
    let sb = StringBuilder()
    sb.append("[")
    for (i in 0..items.size) {
        if (i > 0) {
            sb.append(" ")
        }
        sb.append(templateFormat(items[i]))
    }
    sb.append("]")
    return sb.toString()
}

func templateFormatMap(map: HashMap<String, Any>): String {
    let keys = ArrayList<String>()
    for (pair in map) {
        keys.add(pair[0])
    }
    let sorted = keys.toArray()
    sort(sorted)
    let sb = StringBuilder()
    sb.append("map[")
    for (i in 0..sorted.size) {
        if (i > 0) {
            sb.append(" ")
        }
        sb.append(sorted[i])
        sb.append(":")
        match (map.get(sorted[i])) {
            case Some(value) => sb.append(templateFormat(value))
            case None => ()
        }
    }
    sb.append("]")
    return sb.toString()
}

/// Formats a value the way Go templates print action results (similar to `fmt.Sprint`).
func templateFormat(value: Any): String {
    match (value) {
        case text: String => return text
        case flag: Bool =>
            if (flag) {
                return "true"
            }
            return "false"
        case _: Unit => return "<no value>"
        case map: HashMap<String, Any> => return templateFormatMap(map)
        case image: RGBAImage => return image.toString()
        case _ => ()
    }
    match (templateArrayItems(value)) {
        case Some(items) => return templateFormatArray(items)
        case None => return anyToPlainString(value)
    }
}

/// Formats a value for the template `ToString` helper (upstream `anyToString`).
func templateToString(value: Any): String {
    match (value) {
        case text: String => return text
        case flag: Bool =>
            if (flag) {
                return "true"
            }
            return "false"
        case _: Unit => return ""
        case _ => return anyToPlainString(value)
    }
}

/// Converts a value for the template `ToInt` helper.
func templateToInt(value: Any): Int64 {
    match (value) {
        case text: String =>
            try {
                return Int64.parse(text)
            } catch (e: Exception) {
                return 0
            }
        case number: Float64 => return Int64(number)
        case number: Float32 => return Int64(number)
        case number: Int64 => return number
        case number: Int32 => return Int64(number)
        case number: Int16 => return Int64(number)
        case number: Int8 => return Int64(number)
        case number: UInt64 => return Int64(number)
        case number: UInt32 => return Int64(number)
        case number: UInt16 => return Int64(number)
        case number: UInt8 => return Int64(number)
        case _ => return 0
    }
}

/// Converts a value for the template `ToFloat` helper.
func templateToFloat(value: Any): Float64 {
    match (value) {
        case text: String =>
            try {
                return Float64.parse(text)
            } catch (e: Exception) {
                return 0.0
            }
        case number: Float64 => return number
        case number: Float32 => return Float64(number)
        case number: Int64 => return Float64(number)
        case number: Int32 => return Float64(number)
        case number: Int16 => return Float64(number)
        case number: Int8 => return Float64(number)
        case number: UInt64 => return Float64(number)
        case number: UInt32 => return Float64(number)
        case number: UInt16 => return Float64(number)
        case number: UInt8 => return Float64(number)
        case _ => return 0.0
    }
}

/// Parses `YYYY-MM-DD` for the template `ToDate` helper; invalid input returns today's local date.
func templateToDate(text: String): String {
    try {
        let dayNumber = parseDateToDays(text)
        return formatDays(dayNumber)
    } catch (e: IllegalArgumentException) {
        let now = DateTime.now()
        return "${pad4(now.year)}-${pad2(now.month.toInteger())}-${pad2(now.dayOfMonth)}"
    }
}

/// Quotes a string like Go's `%q` verb.
func templateQuote(text: String): String {
    let sb = StringBuilder(text.size + 2)
    sb.append("\"")
    for (c in text.runes()) {
        if (c == r'"') {
            sb.append("\\\"")
        } else if (c == r'\\') {
            sb.append("\\\\")
        } else if (c == r'\n') {
            sb.append("\\n")
        } else if (c == r'\t') {
            sb.append("\\t")
        } else if (c == r'\r') {
            sb.append("\\r")
        } else {
            sb.append(c)
        }
    }
    sb.append("\"")
    return sb.toString()
}

func templateFormatFloat(value: Float64): String {
    return formatJsonFloat(value)
}

func templateFormatPrintf(args: Array<Any>): String {
    if (args.size == 0) {
        return ""
    }
    let format = templateRequireString(args[0], "printf", 0)
    let runes = format.toRuneArray()
    let sb = StringBuilder()
    var argIndex = 1
    var i = 0
    while (i < runes.size) {
        if (runes[i] != r'%' || i + 1 >= runes.size) {
            sb.append(runes[i])
            i++
            continue
        }
        if (runes[i + 1] == r'%') {
            sb.append("%")
            i += 2
            continue
        }
        var j = i + 1
        while (j < runes.size && (runes[j] == r'-' || runes[j] == r'+' || runes[j] == r' ' || runes[j] == r'0' || runes[j] == r'#')) {
            j++
        }
        while (j < runes.size && runes[j] >= r'0' && runes[j] <= r'9') {
            j++
        }
        if (j < runes.size && runes[j] == r'.') {
            j++
            while (j < runes.size && runes[j] >= r'0' && runes[j] <= r'9') {
                j++
            }
        }
        if (j >= runes.size) {
            sb.append(runes[i])
            i++
            continue
        }
        let verb = runes[j]
        if (argIndex >= args.size) {
            sb.append(templateRunesText(runes, i, j + 1))
            i = j + 1
            continue
        }
        let value = args[argIndex]
        argIndex++
        if (verb == r'q') {
            sb.append(templateQuote(templateToString(value)))
        } else if (verb == r'd') {
            sb.append(templateToInt(value).toString())
        } else if (verb == r's') {
            sb.append(templateToString(value))
        } else if (verb == r'f') {
            sb.append(templateFormatFloat(templateToFloat(value)))
        } else if (verb == r'v') {
            sb.append(templateFormat(value))
        } else {
            sb.append(templateFormat(value))
        }
        i = j + 1
    }
    return sb.toString()
}

func templateRunesText(runes: Array<Rune>, from: Int64, to: Int64): String {
    let sb = StringBuilder()
    for (i in from..to) {
        sb.append(runes[i])
    }
    return sb.toString()
}

/// Reads a string argument or throws a template type error.
///
/// @throws IllegalArgumentException when the argument is missing or not a string
func templateRequireString(value: Any, funcName: String, index: Int64): String {
    match (value) {
        case text: String => return text
        case _ => throw IllegalArgumentException("template: wrong type for value; expected string in ${funcName} arg ${index}")
    }
}

/// Reads an integer argument (signed or unsigned) or throws a template type error.
///
/// @throws IllegalArgumentException when the argument is not an integer
func templateRequireInt(value: Any, funcName: String): Int64 {
    match (value) {
        case number: Int64 => return number
        case number: Int32 => return Int64(number)
        case number: Int16 => return Int64(number)
        case number: Int8 => return Int64(number)
        case number: UInt64 =>
            if (number > UInt64(Int64.Max)) {
                throw IllegalArgumentException("template: integer overflow in ${funcName}")
            }
            return Int64(number)
        case number: UInt32 => return Int64(number)
        case number: UInt16 => return Int64(number)
        case number: UInt8 => return Int64(number)
        case _ => throw IllegalArgumentException("template: wrong type for value; expected int in ${funcName}")
    }
}

/// Reads an unsigned integer argument or throws a template type error.
///
/// @throws IllegalArgumentException when the argument is negative or not an integer
func templateRequireUInt(value: Any, funcName: String): UInt64 {
    match (value) {
        case number: UInt64 => return number
        case number: UInt32 => return UInt64(number)
        case number: UInt16 => return UInt64(number)
        case number: UInt8 => return UInt64(number)
        case number: Int64 =>
            if (number < 0) {
                throw IllegalArgumentException("template: negative value for ${funcName}")
            }
            return UInt64(number)
        case number: Int32 =>
            if (number < 0) {
                throw IllegalArgumentException("template: negative value for ${funcName}")
            }
            return UInt64(number)
        case _ => throw IllegalArgumentException("template: wrong type for value; expected uint in ${funcName}")
    }
}

/// Reads a float argument or throws a template type error.
///
/// @throws IllegalArgumentException when the argument is not numeric
func templateRequireFloat(value: Any, funcName: String): Float64 {
    match (value) {
        case number: Float64 => return number
        case number: Float32 => return Float64(number)
        case number: Int64 => return Float64(number)
        case number: Int32 => return Float64(number)
        case number: Int16 => return Float64(number)
        case number: Int8 => return Float64(number)
        case number: UInt64 => return Float64(number)
        case number: UInt32 => return Float64(number)
        case number: UInt16 => return Float64(number)
        case number: UInt8 => return Float64(number)
        case _ => throw IllegalArgumentException("template: wrong type for value; expected float in ${funcName}")
    }
}

/// Reads a bool argument or throws a template type error.
///
/// @throws IllegalArgumentException when the argument is not a bool
func templateRequireBool(value: Any, funcName: String): Bool {
    match (value) {
        case flag: Bool => return flag
        case _ => throw IllegalArgumentException("template: wrong type for value; expected bool in ${funcName}")
    }
}

/// Converts an array-like argument to `Array<Any>`.
///
/// @throws IllegalArgumentException when the argument is not an array
func templateRequireArray(value: Any, funcName: String): Array<Any> {
    match (templateArrayItems(value)) {
        case Some(items) => return items
        case None => throw IllegalArgumentException("template: wrong type for value; expected array in ${funcName}")
    }
}

/// Reads a string array argument.
///
/// @throws IllegalArgumentException when the argument is not an array of strings
func templateRequireStringArray(value: Any, funcName: String): Array<String> {
    let items = templateRequireArray(value, funcName)
    let out = Array<String>(items.size, repeat: "")
    for (i in 0..items.size) {
        out[i] = templateRequireString(items[i], funcName, i)
    }
    return out
}

/// Reads an int array argument.
///
/// @throws IllegalArgumentException when an element is not an integer
func templateRequireIntArray(value: Any, funcName: String): Array<Int64> {
    let items = templateRequireArray(value, funcName)
    let out = Array<Int64>(items.size, repeat: 0)
    for (i in 0..items.size) {
        out[i] = templateRequireInt(items[i], funcName)
    }
    return out
}

/// Reads a uint array argument.
///
/// @throws IllegalArgumentException when an element is not an unsigned integer
func templateRequireUIntArray(value: Any, funcName: String): Array<UInt64> {
    let items = templateRequireArray(value, funcName)
    let out = Array<UInt64>(items.size, repeat: 0u64)
    for (i in 0..items.size) {
        out[i] = templateRequireUInt(items[i], funcName)
    }
    return out
}

/// Reads a Float64 array argument, accepting Float32/int arrays as well.
///
/// @throws IllegalArgumentException when an element is not numeric
func templateRequireFloatArray(value: Any, funcName: String): Array<Float64> {
    let items = templateRequireArray(value, funcName)
    let out = Array<Float64>(items.size, repeat: 0.0)
    for (i in 0..items.size) {
        out[i] = templateRequireFloat(items[i], funcName)
    }
    return out
}

/// Returns whether a template value is truthy (Go text/template `isTrue` rules).
func templateTruthy(value: Any): Bool {
    match (value) {
        case _: Unit => return false
        case flag: Bool => return flag
        case text: String => return text.size > 0
        case number: Int64 => return number != 0
        case number: Int32 => return number != 0
        case number: Int16 => return number != 0
        case number: Int8 => return number != 0
        case number: UInt64 => return number != 0
        case number: UInt32 => return number != 0
        case number: UInt16 => return number != 0
        case number: UInt8 => return number != 0
        case number: Float64 => return number > 0.0 || number < 0.0
        case number: Float32 => return number > 0.0 || number < 0.0
        case map: HashMap<String, Any> => return map.size > 0
        case _ => ()
    }
    match (templateArrayItems(value)) {
        case Some(items) => return items.size > 0
        case None => return true
    }
}

/// @throws IllegalArgumentException when the field does not exist on the value
func templateField(value: Any, field: String): Any {
    match (value) {
        case options: TemplateOptions =>
            if (field == "Data") {
                return options.data
            }
            if (field == "Funcs") {
                return options.funcs
            }
            throw IllegalArgumentException("template: can't evaluate field ${field}")
        case map: HashMap<String, Any> =>
            match (map.get(field)) {
                case Some(item) => return item
                case None => return ()
            }
        case _ => throw IllegalArgumentException("template: can't evaluate field ${field}")
    }
}

/// @throws IllegalArgumentException when the variable is undefined
func templateLookupVar(scope: TemplateScope, name: String): Any {
    match (scope.lookup(name)) {
        case Some(value) => return value
        case None => throw IllegalArgumentException("template: undefined variable: ${name}")
    }
}

func templateApplyFields(base: Any, fields: Array<String>): Any {
    var value = base
    for (field in fields) {
        value = templateField(value, field)
    }
    return value
}
