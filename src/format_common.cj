package gofakeit4cj

// Shared helpers for the format generators.

func randomFormatFields(f: Faker): Array<Field> {
    let count = f.number(1, 5)
    let fields = Array<Field>(count, repeat: Field())
    for (i in 0..count) {
        let picked = getRandomSimpleFunc(f)
        fields[i] = Field(name: picked[0], function: picked[0])
    }
    return fields
}

/// Resolves [fieldName] or throws when no lookup is registered.
/// @throws IllegalArgumentException when the lookup does not exist
func lookupForField(fieldName: String): Info {
    match (getFuncLookup(fieldName)) {
        case Some(info) => return info
        case None => throw IllegalArgumentException("invalid function, ${fieldName} does not exist")
    }
}

/// Runs the Generate callback of [info], throwing when it has none.
/// @throws IllegalArgumentException when [info] has no Generate callback
func callLookupGenerate(f: Faker, info: Info, params: MapParams): Any {
    match (info.generate) {
        case Some(generate) => return generate(f, Some(params), info)
        case None => throw IllegalArgumentException("lookup ${info.display} has no generator")
    }
}

func formatFieldJsonValues(fieldsJson: Array<String>): Array<Field> {
    let fields = Array<Field>(fieldsJson.size, repeat: Field())
    for (i in 0..fieldsJson.size) {
        fields[i] = parseFieldJson(fieldsJson[i])
    }
    return fields
}
