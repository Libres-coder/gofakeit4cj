package gofakeit4cj

// Fixed width table generator (upstream generate.go).

func fixedWidthDefaultFields(): Array<Field> {
    let fieldParams = newMapParams()
    fieldParams.add("special", "false")
    fieldParams.add("space", "false")
    return [
        Field(name: "Name", function: "{firstname} {lastname}"),
        Field(name: "Email", function: "email"),
        Field(name: "Password", function: "password", params: fieldParams)
    ]
}

func fixedWidthColumn(f: Faker, field: Field, rowCount: Int64): Array<String> {
    let column = Array<String>(rowCount + 1, repeat: "")
    column[0] = field.name
    if (field.function == "autoincrement") {
        for (i in 1..=rowCount) {
            column[i] = i.toString()
        }
        return column
    }
    match (getFuncLookup(field.function)) {
        case None =>
            for (i in 1..=rowCount) {
                column[i] = f.generate(field.function)
            }
        case Some(info) =>
            for (i in 1..=rowCount) {
                let value = callLookupGenerate(f, info, field.params)
                column[i] = anyToPlainString(value)
            }
    }
    return column
}

func fixedWidthColumnWidth(column: Array<String>): Int64 {
    var width = 0
    for (value in column) {
        let candidate = value.toRuneArray().size + 5
        if (width < candidate) {
            width = candidate
        }
    }
    return width
}

func fixedWidthRow(columns: Array<Array<String>>, widths: Array<Int64>, row: Int64): String {
    let sb = StringBuilder()
    for (j in 0..columns.size) {
        let value = columns[j][row]
        sb.append(value)
        if (j < columns.size - 1) {
            let padding = widths[j] - value.toRuneArray().size
            for (_ in 0..padding) {
                sb.append(" ")
            }
        }
    }
    let text = sb.toString()
    let runes = text.toRuneArray()
    var end = runes.size
    while (end > 0 && runes[end - 1] == r' ') {
        end--
    }
    let trimmed = StringBuilder()
    for (k in 0..end) {
        trimmed.append(runes[k])
    }
    return trimmed.toString()
}

extend Faker {
    /// Upstream `FixedWidth`: renders a padded column table.
    /// Passing None (or zero rowCount / no fields) uses the upstream defaults.
    ///
    /// @throws IllegalArgumentException when a lookup without a generator is referenced
    public func fixedWidth(options!: ?FixedWidthOptions = None): String {
        let opts = match (options) {
            case Some(value) => value
            case None => FixedWidthOptions()
        }
        let rowCount = if (opts.rowCount <= 0) { this.number(0, 9) + 1 } else { opts.rowCount }
        let fields = if (opts.fields.size == 0) { fixedWidthDefaultFields() } else { opts.fields }
        let columns = Array<Array<String>>(fields.size, repeat: Array<String>())
        var hasHeader = false
        for (j in 0..fields.size) {
            columns[j] = fixedWidthColumn(this, fields[j], rowCount)
            if (fields[j].name != "") {
                hasHeader = true
            }
        }
        let widths = Array<Int64>(fields.size, repeat: 0)
        for (j in 0..fields.size) {
            widths[j] = fixedWidthColumnWidth(columns[j])
        }
        let sb = StringBuilder()
        for (row in 0..=rowCount) {
            if (!hasHeader && row == 0) {
                continue
            }
            sb.append(fixedWidthRow(columns, widths, row))
            if (row < rowCount) {
                sb.append("\n")
            }
        }
        return sb.toString()
    }
}
