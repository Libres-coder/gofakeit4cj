package gofakeit4cj

import std.time.DateTime

// SQL generator (upstream sql.go).

func sqlWriteQuoted(sb: StringBuilder, text: String): Unit {
    sb.append("'")
    for (c in text.runes()) {
        if (c == r'\'') {
            sb.append("''")
        } else {
            sb.append(c)
        }
    }
    sb.append("'")
}

func sqlWriteValue(sb: StringBuilder, outputKind: String, value: Any): Unit {
    match (value) {
        case option: Option<Any> =>
            match (option) {
                case Some(inner) =>
                    sqlWriteValue(sb, outputKind, inner)
                    return
                case None =>
                    sb.append("NULL")
                    return
            }
        case _ => ()
    }
    match (value) {
        case time: DateTime =>
            sqlWriteQuoted(sb, time.toString())
            return
        case _ => ()
    }
    if (outputKind == "string" || outputKind == "[]byte") {
        sqlWriteQuoted(sb, anyToPlainString(value))
        return
    }
    match (value) {
        case text: String => sqlWriteQuoted(sb, text)
        case flag: Bool =>
            sb.append(if (flag) { "true" } else { "false" })
        case number: Int64 => sb.append(number.toString())
        case number: Int32 => sb.append(number.toString())
        case number: Int16 => sb.append(number.toString())
        case number: Int8 => sb.append(number.toString())
        case number: UInt64 => sb.append(number.toString())
        case number: UInt32 => sb.append(number.toString())
        case number: UInt16 => sb.append(number.toString())
        case number: UInt8 => sb.append(number.toString())
        case number: Float64 => sb.append(formatJsonFloat(number))
        case number: Float32 => sb.append(formatJsonFloat(Float64(number)))
        case _ => sqlWriteQuoted(sb, jsonNodeToString(valueToJsonNode(value), false, 0))
    }
}

func sqlValidateFields(fields: Array<Field>): Unit {
    for (field in fields) {
        if (field.function != "autoincrement") {
            let _ = lookupForField(field.function)
        }
    }
}

func sqlWriteRow(sb: StringBuilder, f: Faker, fields: Array<Field>, row: Int64): Unit {
    sb.append("(")
    for (i in 0..fields.size) {
        if (i > 0) {
            sb.append(", ")
        }
        let field = fields[i]
        if (field.function == "autoincrement") {
            sb.append((row + 1).toString())
        } else {
            let info = lookupForField(field.function)
            let value = callLookupGenerate(f, info, field.params)
            sqlWriteValue(sb, info.output, value)
        }
    }
    sb.append(")")
}

extend Faker {
    /// Upstream `SQL`: renders INSERT statements for [options]. Invalid options throw.
    ///
    /// @throws IllegalArgumentException when the table, fields or count are invalid
    public func sql(options: SQLOptions): String {
        if (options.table == "") {
            throw IllegalArgumentException("must provide table name to generate SQL")
        }
        if (options.fields.size == 0) {
            throw IllegalArgumentException("must pass fields in order to generate SQL queries")
        }
        if (options.count <= 0) {
            throw IllegalArgumentException("must have entry count")
        }
        sqlValidateFields(options.fields)
        let sb = StringBuilder()
        sb.append("INSERT INTO ${options.table} (")
        for (i in 0..options.fields.size) {
            if (i > 0) {
                sb.append(", ")
            }
            sb.append(options.fields[i].name)
        }
        sb.append(") VALUES ")
        for (row in 0..options.count) {
            sqlWriteRow(sb, this, options.fields, row)
            if (row == options.count - 1) {
                sb.append(";")
            } else {
                sb.append(",")
            }
        }
        return sb.toString()
    }
}
