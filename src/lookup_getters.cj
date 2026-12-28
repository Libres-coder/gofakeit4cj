package gofakeit4cj

import std.convert.Parsable

// Info getter methods (upstream lookup.go Get* helpers), used by lookup
// Generate callbacks to read parameters with defaults and type conversion.

func paramDefaultValues(param: Param): Array<String> {
    let def = param.defaultValue
    if (def.startsWith("[") && def.endsWith("]")) {
        if (def == "[]" && param.paramType.startsWith("[")) {
            return Array<String>()
        }
        let inner = def[1..def.size - 1]
        return inner.split(",")
    }
    return [def]
}

extend Info {
    /// Returns the declared param [field] and the values supplied for it (or its default).
    ///
    /// @throws IllegalArgumentException when the param is unknown or has no value and no default
    public func getField(m: ?MapParams, field: String): (Param, Array<String>) {
        var found: ?Param = None
        for (param in this.params) {
            if (param.field == field) {
                found = Some(param)
                break
            }
        }
        let param = match (found) {
            case Some(value) => value
            case None => throw IllegalArgumentException("could not find param field ${field}")
        }
        let hasDefault = param.defaultValue != ""
        match (m) {
            case Some(map) =>
                let isList = param.paramType.startsWith("[")
                if (!map.hasField(field) || (map.get(field).size == 0 && !isList)) {
                    if (hasDefault) {
                        return (param, paramDefaultValues(param))
                    }
                    throw IllegalArgumentException("could not find field: ${field}")
                }
                return (param, map.get(field))
            case None =>
                if (hasDefault) {
                    return (param, paramDefaultValues(param))
                }
                throw IllegalArgumentException("could not find field: ${field}")
        }
    }

    /// Returns the first value of [field] as a string.
    ///
    /// @throws IllegalArgumentException when the field is missing or has no value
    public func getString(m: ?MapParams, field: String): String {
        let (_, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("could not find field: ${field}")
        }
        return values[0]
    }

    /// Returns all values of [field].
    ///
    /// @throws IllegalArgumentException when the field is missing or has no value
    public func getStringArray(m: ?MapParams, field: String): Array<String> {
        let (_, values) = getField(m, field)
        return values
    }

    /// Reads the first value of [field] as `Any`: integer, float, bool, JSON
    /// value (array/object/string/null) or the raw string (upstream `GetAny`).
    ///
    /// @throws IllegalArgumentException when the field is missing or has no value
    public func getAny(m: ?MapParams, field: String): Any {
        let (_, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("could not find field: ${field}")
        }
        let raw = values[0]
        try {
            return Int64.parse(raw)
        } catch (e: Exception) {
            ()
        }
        try {
            return Float64.parse(raw)
        } catch (e: Exception) {
            ()
        }
        let lower = asciiLower(raw)
        if (lower == "t" || lower == "true") {
            return true
        }
        if (lower == "f" || lower == "false") {
            return false
        }
        try {
            return jsonNodeToAny(jsonParse(raw))
        } catch (e: IllegalArgumentException) {
            ()
        }
        return raw
    }

    /// Parses the first value of [field] as a bool ("1", "t", "true", "0", "f", "false", any case).
    ///
    /// @throws IllegalArgumentException when the field is missing or the value is not a bool
    public func getBool(m: ?MapParams, field: String): Bool {
        let (param, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("${param.field} field could not parse to bool value")
        }
        let lower = asciiLower(values[0])
        if (lower == "1" || lower == "t" || lower == "true") {
            return true
        }
        if (lower == "0" || lower == "f" || lower == "false") {
            return false
        }
        throw IllegalArgumentException("${param.field} field could not parse to bool value")
    }

    /// Parses the first value of [field] as an Int64.
    ///
    /// @throws IllegalArgumentException when the field is missing or the value is not an integer
    public func getInt(m: ?MapParams, field: String): Int64 {
        let (param, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("${param.field} field could not parse to int value")
        }
        try {
            return Int64.parse(values[0])
        } catch (e: Exception) {
            throw IllegalArgumentException("${param.field} field could not parse to int value")
        }
    }

    /// Parses the first value of [field] as a non-negative integer (upstream uint).
    ///
    /// @throws IllegalArgumentException when the field is missing or the value is not an unsigned integer
    public func getUint(m: ?MapParams, field: String): Int64 {
        let (param, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("${param.field} field could not parse to int value")
        }
        try {
            let parsed = UInt64.parse(values[0])
            if (parsed > UInt64(Int64.Max)) {
                throw IllegalArgumentException("${param.field} field could not parse to int value")
            }
            return Int64(parsed)
        } catch (e: Exception) {
            throw IllegalArgumentException("${param.field} field could not parse to int value")
        }
    }

    /// Parses the first value of [field] as a Float64.
    ///
    /// @throws IllegalArgumentException when the field is missing or the value is not a number
    public func getFloat64(m: ?MapParams, field: String): Float64 {
        let (param, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("${param.field} field could not parse to float value")
        }
        try {
            return Float64.parse(values[0])
        } catch (e: Exception) {
            throw IllegalArgumentException("${param.field} field could not parse to float value")
        }
    }

    /// Parses the first value of [field] as a Float32.
    ///
    /// @throws IllegalArgumentException when the field is missing or the value is not a number
    public func getFloat32(m: ?MapParams, field: String): Float32 {
        let (param, values) = getField(m, field)
        if (values.size == 0) {
            throw IllegalArgumentException("${param.field} field could not parse to float value")
        }
        try {
            return Float32(Float64.parse(values[0]))
        } catch (e: Exception) {
            throw IllegalArgumentException("${param.field} field could not parse to float value")
        }
    }

    /// Parses every value of [field] as an Int64.
    ///
    /// @throws IllegalArgumentException when a value is not an integer
    public func getIntArray(m: ?MapParams, field: String): Array<Int64> {
        let (_, values) = getField(m, field)
        let result = Array<Int64>(values.size, repeat: 0)
        for (i in 0..values.size) {
            try {
                result[i] = Int64.parse(values[i])
            } catch (e: Exception) {
                throw IllegalArgumentException("${values[i]} value could not parse to int")
            }
        }
        return result
    }

    /// Parses every value of [field] as a non-negative integer (upstream uint).
    ///
    /// @throws IllegalArgumentException when a value is not an unsigned integer
    public func getUintArray(m: ?MapParams, field: String): Array<Int64> {
        let (_, values) = getField(m, field)
        let result = Array<Int64>(values.size, repeat: 0)
        for (i in 0..values.size) {
            try {
                let parsed = UInt64.parse(values[i])
                if (parsed > UInt64(Int64.Max)) {
                    throw IllegalArgumentException("${values[i]} value could not parse to uint")
                }
                result[i] = Int64(parsed)
            } catch (e: Exception) {
                throw IllegalArgumentException("${values[i]} value could not parse to uint")
            }
        }
        return result
    }

    /// Parses every value of [field] as a Float32.
    ///
    /// @throws IllegalArgumentException when a value is not a number
    public func getFloat32Array(m: ?MapParams, field: String): Array<Float32> {
        let (_, values) = getField(m, field)
        let result = Array<Float32>(values.size, repeat: 0.0)
        for (i in 0..values.size) {
            try {
                result[i] = Float32(Float64.parse(values[i]))
            } catch (e: Exception) {
                throw IllegalArgumentException("${values[i]} value could not parse to float")
            }
        }
        return result
    }
}
