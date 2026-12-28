package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap

// Built-in Go text/template functions: comparisons, logical operators, len,
// index, print/printf/println.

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
    if (templateIsNilValue(left) || templateIsNilValue(right)) {
        return templateIsNilValue(left) && templateIsNilValue(right)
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
