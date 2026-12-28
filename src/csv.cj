package gofakeit4cj

// CSV generator (upstream csv.go).

func csvEscapeField(value: String, delimiter: String): String {
    let first = if (value.size > 0) { value[0..1] } else { "" }
    let needsQuote = value.contains(delimiter) || value.contains("\"") || value.contains("\n") || value.contains("\r") || first == " " || first == "\t" || value == "\\."
    if (!needsQuote) {
        return value
    }
    let sb = StringBuilder()
    sb.append("\"")
    for (c in value.runes()) {
        if (c == r'"') {
            sb.append("\"\"")
        } else {
            sb.append(c)
        }
    }
    sb.append("\"")
    return sb.toString()
}

func appendCsvRecord(sb: StringBuilder, values: Array<String>, delimiter: String): Unit {
    for (i in 0..values.size) {
        if (i > 0) {
            sb.append(delimiter)
        }
        sb.append(csvEscapeField(values[i], delimiter))
    }
    sb.append("\n")
}

func csvFieldText(outputKind: String, value: Any): String {
    if (outputKind != "[]byte") {
        return anyToPlainString(value)
    }
    match (value) {
        case text: String =>
            let node = valueToOutputJsonNode(text, "[]byte")
            match (node) {
                case JsonNull => return "<nil>"
                case JsonString(item) => return item
                case JsonNumber(item) => return item
                case JsonBool(flag) => return if (flag) { "true" } else { "false" }
                case _ => return jsonNodeToString(node, false, 0)
            }
        case _ => return anyToPlainString(value)
    }
}

func randomCSVOptions(f: Faker): CSVOptions {
    return CSVOptions(
        delimiter: f.randomString([",", "\t"]),
        rowCount: f.number(1, 10),
        fields: randomFormatFields(f)
    )
}

extend Faker {
    /// Upstream `CSV`: renders rows of fields as CSV text.
    /// Passing None builds a random set of rows/fields. Invalid options throw.
    ///
    /// @throws IllegalArgumentException when the delimiter, fields or row count are invalid
    public func csv(options!: ?CSVOptions = None): String {
        let opts = match (options) {
            case Some(value) => value
            case None => randomCSVOptions(this)
        }
        let lower = asciiLower(opts.delimiter)
        let delimiter: String
        if (lower == "" || lower == ",") {
            delimiter = ","
        } else if (lower == "tab" || opts.delimiter == "\t") {
            delimiter = "\t"
        } else if (lower == ";") {
            delimiter = ";"
        } else {
            throw IllegalArgumentException("invalid delimiter type")
        }
        if (opts.fields.size == 0) {
            throw IllegalArgumentException("must pass fields in order to build json object(s)")
        }
        if (opts.rowCount <= 0) {
            throw IllegalArgumentException("must have row count")
        }
        let sb = StringBuilder()
        let header = Array<String>(opts.fields.size, repeat: "")
        for (i in 0..opts.fields.size) {
            header[i] = opts.fields[i].name
        }
        appendCsvRecord(sb, header, delimiter)
        for (row in 0..opts.rowCount) {
            let values = Array<String>(opts.fields.size, repeat: "")
            for (i in 0..opts.fields.size) {
                let field = opts.fields[i]
                if (field.function == "autoincrement") {
                    values[i] = (row + 1).toString()
                } else {
                    let info = lookupForField(field.function)
                    let raw = callLookupGenerate(this, info, field.params)
                    values[i] = csvFieldText(info.output, raw)
                }
            }
            appendCsvRecord(sb, values, delimiter)
        }
        return sb.toString()
    }
}
