package gofakeit4cj

import std.collection.ArrayList

// XML generator (upstream xml.go).

func xmlEscapeText(text: String): String {
    let sb = StringBuilder()
    for (c in text.runes()) {
        if (c == r'&') {
            sb.append("&amp;")
        } else if (c == r'<') {
            sb.append("&lt;")
        } else if (c == r'>') {
            sb.append("&gt;")
        } else if (c == r'"') {
            sb.append("&#34;")
        } else if (c == r'\'') {
            sb.append("&#39;")
        } else if (c == r'\t') {
            sb.append("&#x9;")
        } else if (c == r'\n') {
            sb.append("&#xA;")
        } else if (c == r'\r') {
            sb.append("&#xD;")
        } else {
            sb.append(c)
        }
    }
    return sb.toString()
}

func appendXmlIndent(sb: StringBuilder, level: Int64): Unit {
    for (_ in 0..level) {
        sb.append("    ")
    }
}

func appendXmlLeaf(sb: StringBuilder, name: String, text: String): Unit {
    sb.append("<${name}>")
    sb.append(xmlEscapeText(text))
    sb.append("</${name}>")
}

func appendXmlChildren(sb: StringBuilder, name: String, children: ArrayList<(String, JsonNode)>, indent: Bool, level: Int64): Unit {
    if (children.size == 0) {
        return
    }
    sb.append("<${name}>")
    if (indent) {
        sb.append("\n")
    }
    for (child in children) {
        if (indent) {
            appendXmlIndent(sb, level + 1)
        }
        appendXmlNode(sb, child[0], child[1], indent, level + 1)
        if (indent) {
            sb.append("\n")
        }
    }
    if (indent) {
        appendXmlIndent(sb, level)
    }
    sb.append("</${name}>")
}

func appendXmlNode(sb: StringBuilder, name: String, node: JsonNode, indent: Bool, level: Int64): Unit {
    match (node) {
        case JsonNull => ()
        case JsonBool(flag) =>
            appendXmlLeaf(sb, name, if (flag) { "true" } else { "false" })
        case JsonNumber(number) => appendXmlLeaf(sb, name, number)
        case JsonString(text) => appendXmlLeaf(sb, name, text)
        case JsonArray(items) =>
            let children = ArrayList<(String, JsonNode)>()
            for (item in items) {
                children.add(("value", item))
            }
            appendXmlChildren(sb, name, children, indent, level)
        case JsonObject(entries) => appendXmlChildren(sb, name, entries, indent, level)
    }
}

func xmlFieldEntries(f: Faker, fields: Array<Field>, autoincrement: Int64): ArrayList<(String, JsonNode)> {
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
    return entries
}

func randomXMLOptions(f: Faker): XMLOptions {
    return XMLOptions(
        xmlType: f.randomString(["array", "single"]),
        rowCount: f.number(1, 10),
        indent: false,
        fields: randomFormatFields(f)
    )
}

extend Faker {
    /// Upstream `XML`: renders a single record or an array of records as XML.
    /// Passing None builds a random set of options. Invalid options throw.
    ///
    /// @throws IllegalArgumentException when the type, fields or row count are invalid
    public func xml(options!: ?XMLOptions = None): String {
        let opts = match (options) {
            case Some(value) => value
            case None => randomXMLOptions(this)
        }
        if (opts.xmlType != "single" && opts.xmlType != "array") {
            throw IllegalArgumentException("invalid type, must be array or object")
        }
        if (opts.fields.size == 0) {
            throw IllegalArgumentException("must pass fields in order to build json object(s)")
        }
        let rootElement = if (opts.rootElement == "") { "xml" } else { opts.rootElement }
        let recordElement = if (opts.recordElement == "") { "record" } else { opts.recordElement }
        let sb = StringBuilder()
        if (opts.xmlType == "single") {
            let entries = xmlFieldEntries(this, opts.fields, 1)
            appendXmlNode(sb, rootElement, JsonObject(entries), opts.indent, 0)
            return sb.toString()
        }
        if (opts.rowCount <= 0) {
            throw IllegalArgumentException("must have row count")
        }
        sb.append("<${rootElement}>")
        if (opts.indent) {
            sb.append("\n")
        }
        for (row in 1..=opts.rowCount) {
            if (opts.indent) {
                appendXmlIndent(sb, 1)
            }
            appendXmlNode(sb, recordElement, JsonObject(xmlFieldEntries(this, opts.fields, row)), opts.indent, 1)
            if (opts.indent) {
                sb.append("\n")
            }
        }
        if (opts.indent) {
            appendXmlIndent(sb, 0)
        }
        sb.append("</${rootElement}>")
        return sb.toString()
    }
}
