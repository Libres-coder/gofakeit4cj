package gofakeit4cj

import std.collection.ArrayList

// JSON generator (upstream json.go).

func randomJSONOptions(f: Faker): JSONOptions {
    return JSONOptions(
        jsonType: f.randomString(["array", "object"]),
        rowCount: f.number(1, 10),
        indent: false,
        fields: randomFormatFields(f)
    )
}

func buildJSONObject(f: Faker, fields: Array<Field>, autoincrement: Int64): JsonNode {
    let entries = ArrayList<(String, JsonNode)>()
    for (field in fields) {
        if (field.function == "autoincrement") {
            entries.add((field.name, JsonNumber(autoincrement.toString())))
        } else {
            let info = lookupForField(field.function)
            let raw = callLookupGenerate(f, info, field.params)
            entries.add((field.name, valueToOutputJsonNode(raw, info.output)))
        }
    }
    return JsonObject(entries)
}

extend Faker {
    /// Upstream `JSON`: renders an object or an array of objects.
    /// Passing None builds a random set of options. Invalid options throw.
    ///
    /// @throws IllegalArgumentException when the type, fields or row count are invalid
    public func json(options!: ?JSONOptions = None): String {
        let opts = match (options) {
            case Some(value) => value
            case None => randomJSONOptions(this)
        }
        if (opts.jsonType != "array" && opts.jsonType != "object") {
            throw IllegalArgumentException("invalid type, must be array or object")
        }
        if (opts.fields.size == 0) {
            throw IllegalArgumentException("must pass fields in order to build json object(s)")
        }
        if (opts.jsonType == "object") {
            return jsonNodeToString(buildJSONObject(this, opts.fields, 1), opts.indent, 0)
        }
        if (opts.rowCount <= 0) {
            throw IllegalArgumentException("must have row count")
        }
        let items = ArrayList<JsonNode>()
        for (row in 0..opts.rowCount) {
            items.add(buildJSONObject(this, opts.fields, row + 1))
        }
        return jsonNodeToString(JsonArray(items), opts.indent, 0)
    }
}
