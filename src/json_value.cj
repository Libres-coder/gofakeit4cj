package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.convert.Parsable
import std.sort.sort
import std.time.DateTime

// Internal JSON tree, parser and serializer shared by the CSV/JSON/XML/SQL/
// FixedWidth generators and the lookup `fields` parameter.

enum JsonNode {
    | JsonNull
    | JsonBool(Bool)
    | JsonNumber(String)
    | JsonString(String)
    | JsonArray(ArrayList<JsonNode>)
    | JsonObject(ArrayList<(String, JsonNode)>)
}

func jsonHexDigit(value: Int64): Rune {
    if (value < 10) {
        return Rune(UInt32(48) + UInt32(value))
    }
    return Rune(UInt32(87) + UInt32(value))
}

func jsonHex4(code: Int64): String {
    let sb = StringBuilder()
    sb.append(jsonHexDigit((code >> 12) & 15))
    sb.append(jsonHexDigit((code >> 8) & 15))
    sb.append(jsonHexDigit((code >> 4) & 15))
    sb.append(jsonHexDigit(code & 15))
    return sb.toString()
}

func jsonEscapeString(text: String): String {
    let sb = StringBuilder()
    sb.append("\"")
    for (c in text.runes()) {
        if (c == r'"') {
            sb.append("\\\"")
        } else if (c == r'\\') {
            sb.append("\\\\")
        } else if (c == r'\n') {
            sb.append("\\n")
        } else if (c == r'\r') {
            sb.append("\\r")
        } else if (c == r'\t') {
            sb.append("\\t")
        } else {
            let code = Int64(UInt32(c))
            if (code < 32) {
                sb.append("\\u")
                sb.append(jsonHex4(code))
            } else {
                sb.append(c)
            }
        }
    }
    sb.append("\"")
    return sb.toString()
}

func formatJsonFloat(value: Float64): String {
    let text = value.toString()
    if (text.contains(".") && !text.contains("e") && !text.contains("E")) {
        var end = text.size
        while (end > 0 && text[end - 1..end] == "0") {
            end--
        }
        if (end > 0 && text[end - 1..end] == ".") {
            end--
        }
        if (end != text.size) {
            return text[0..end]
        }
    }
    return text
}

class JsonParser {
    private let runes: Array<Rune>
    private var pos: Int64 = 0

    init(source: String) {
        this.runes = source.toRuneArray()
    }

    /// @throws IllegalArgumentException when the text has trailing characters
    func parse(): JsonNode {
        skipWhitespace()
        let node = parseValue()
        skipWhitespace()
        if (pos != runes.size) {
            throw IllegalArgumentException("invalid json: trailing characters")
        }
        return node
    }

    private func skipWhitespace(): Unit {
        while (pos < runes.size && (runes[pos] == r' ' || runes[pos] == r'\n' || runes[pos] == r'\r' || runes[pos] == r'\t')) {
            pos++
        }
    }

    /// @throws IllegalArgumentException when the value is malformed
    private func parseValue(): JsonNode {
        if (pos >= runes.size) {
            throw IllegalArgumentException("invalid json: unexpected end")
        }
        let c = runes[pos]
        if (c == r'"') {
            return JsonString(parseString())
        }
        if (c == r'{') {
            return parseObject()
        }
        if (c == r'[') {
            return parseArray()
        }
        if (c == r't') {
            matchWord("true")
            return JsonBool(true)
        }
        if (c == r'f') {
            matchWord("false")
            return JsonBool(false)
        }
        if (c == r'n') {
            matchWord("null")
            return JsonNull
        }
        if (c == r'-' || (c >= r'0' && c <= r'9')) {
            return JsonNumber(parseNumber())
        }
        throw IllegalArgumentException("invalid json: unexpected token")
    }

    /// @throws IllegalArgumentException when the literal does not match [word]
    private func matchWord(word: String): Unit {
        let expected = word.toRuneArray()
        if (pos + expected.size > runes.size) {
            throw IllegalArgumentException("invalid json: bad literal")
        }
        for (i in 0..expected.size) {
            if (runes[pos + i] != expected[i]) {
                throw IllegalArgumentException("invalid json: bad literal")
            }
        }
        pos += expected.size
    }

    /// @throws IllegalArgumentException when the string is malformed
    private func parseString(): String {
        pos++
        let sb = StringBuilder()
        while (pos < runes.size) {
            let c = runes[pos]
            if (c == r'"') {
                pos++
                return sb.toString()
            }
            if (c == r'\\') {
                pos++
                parseEscape(sb)
                continue
            }
            if (Int64(UInt32(c)) < 32) {
                throw IllegalArgumentException("invalid json: control character in string")
            }
            sb.append(c)
            pos++
        }
        throw IllegalArgumentException("invalid json: unterminated string")
    }

    /// @throws IllegalArgumentException when the escape sequence is malformed
    private func parseEscape(sb: StringBuilder): Unit {
        if (pos >= runes.size) {
            throw IllegalArgumentException("invalid json: bad escape")
        }
        let esc = runes[pos]
        pos++
        if (esc == r'"') {
            sb.append(r'"')
        } else if (esc == r'\\') {
            sb.append(r'\\')
        } else if (esc == r'/') {
            sb.append(r'/')
        } else if (esc == r'b') {
            sb.append(Rune(UInt32(8)))
        } else if (esc == r'f') {
            sb.append(Rune(UInt32(12)))
        } else if (esc == r'n') {
            sb.append(r'\n')
        } else if (esc == r'r') {
            sb.append(r'\r')
        } else if (esc == r't') {
            sb.append(r'\t')
        } else if (esc == r'u') {
            parseUnicodeEscape(sb)
        } else {
            throw IllegalArgumentException("invalid json: bad escape")
        }
    }

    /// @throws IllegalArgumentException when the unicode escape is malformed
    private func parseUnicodeEscape(sb: StringBuilder): Unit {
        let first = parseHex4()
        if (first >= 0xD800 && first <= 0xDBFF) {
            if (pos + 1 >= runes.size || runes[pos] != r'\\' || runes[pos + 1] != r'u') {
                throw IllegalArgumentException("invalid json: lone surrogate")
            }
            pos += 2
            let second = parseHex4()
            if (second < 0xDC00 || second > 0xDFFF) {
                throw IllegalArgumentException("invalid json: bad surrogate")
            }
            let code = 0x10000 + ((first - 0xD800) << 10) + (second - 0xDC00)
            sb.append(Rune(UInt32(code)))
        } else {
            sb.append(Rune(UInt32(first)))
        }
    }

    /// @throws IllegalArgumentException when the escape is not four hex digits
    private func parseHex4(): Int64 {
        if (pos + 4 > runes.size) {
            throw IllegalArgumentException("invalid json: bad unicode escape")
        }
        var value = 0
        for (i in 0..4) {
            let c = runes[pos + i]
            let digit: Int64
            if (c >= r'0' && c <= r'9') {
                digit = Int64(UInt32(c) - UInt32(r'0'))
            } else if (c >= r'a' && c <= r'f') {
                digit = Int64(UInt32(c) - UInt32(r'a')) + 10
            } else if (c >= r'A' && c <= r'F') {
                digit = Int64(UInt32(c) - UInt32(r'A')) + 10
            } else {
                throw IllegalArgumentException("invalid json: bad unicode escape")
            }
            value = value * 16 + digit
        }
        pos += 4
        return value
    }

    /// @throws IllegalArgumentException when the number is malformed
    private func parseNumber(): String {
        let start = pos
        if (runes[pos] == r'-') {
            pos++
        }
        var digits = 0
        while (pos < runes.size && runes[pos] >= r'0' && runes[pos] <= r'9') {
            pos++
            digits++
        }
        if (digits == 0) {
            throw IllegalArgumentException("invalid json: bad number")
        }
        if (pos < runes.size && runes[pos] == r'.') {
            pos++
            var frac = 0
            while (pos < runes.size && runes[pos] >= r'0' && runes[pos] <= r'9') {
                pos++
                frac++
            }
            if (frac == 0) {
                throw IllegalArgumentException("invalid json: bad number")
            }
        }
        if (pos < runes.size && (runes[pos] == r'e' || runes[pos] == r'E')) {
            pos++
            if (pos < runes.size && (runes[pos] == r'+' || runes[pos] == r'-')) {
                pos++
            }
            var exp = 0
            while (pos < runes.size && runes[pos] >= r'0' && runes[pos] <= r'9') {
                pos++
                exp++
            }
            if (exp == 0) {
                throw IllegalArgumentException("invalid json: bad number")
            }
        }
        return jsonRunesSlice(start, pos)
    }

    private func jsonRunesSlice(from: Int64, to: Int64): String {
        let sb = StringBuilder()
        for (i in from..to) {
            sb.append(runes[i])
        }
        return sb.toString()
    }

    /// @throws IllegalArgumentException when the array is malformed
    private func parseArray(): JsonNode {
        pos++
        let items = ArrayList<JsonNode>()
        skipWhitespace()
        if (pos < runes.size && runes[pos] == r']') {
            pos++
            return JsonArray(items)
        }
        while (pos < runes.size) {
            skipWhitespace()
            items.add(parseValue())
            skipWhitespace()
            if (pos < runes.size && runes[pos] == r',') {
                pos++
                continue
            }
            if (pos < runes.size && runes[pos] == r']') {
                pos++
                return JsonArray(items)
            }
            throw IllegalArgumentException("invalid json: expected , or ]")
        }
        throw IllegalArgumentException("invalid json: unterminated array")
    }

    /// @throws IllegalArgumentException when the object is malformed
    private func parseObject(): JsonNode {
        pos++
        let entries = ArrayList<(String, JsonNode)>()
        skipWhitespace()
        if (pos < runes.size && runes[pos] == r'}') {
            pos++
            return JsonObject(entries)
        }
        while (pos < runes.size) {
            skipWhitespace()
            if (pos >= runes.size || runes[pos] != r'"') {
                throw IllegalArgumentException("invalid json: expected string key")
            }
            let key = parseString()
            skipWhitespace()
            if (pos >= runes.size || runes[pos] != r':') {
                throw IllegalArgumentException("invalid json: expected :")
            }
            pos++
            skipWhitespace()
            let value = parseValue()
            entries.add((key, value))
            skipWhitespace()
            if (pos < runes.size && runes[pos] == r',') {
                pos++
                continue
            }
            if (pos < runes.size && runes[pos] == r'}') {
                pos++
                return JsonObject(entries)
            }
            throw IllegalArgumentException("invalid json: expected , or }")
        }
        throw IllegalArgumentException("invalid json: unterminated object")
    }
}

func jsonParse(text: String): JsonNode {
    return JsonParser(text).parse()
}

func appendJsonIndent(sb: StringBuilder, level: Int64): Unit {
    for (_ in 0..level) {
        sb.append("    ")
    }
}

func appendJsonArrayNode(sb: StringBuilder, items: ArrayList<JsonNode>, indent: Bool, level: Int64): Unit {
    if (items.size == 0) {
        sb.append("[]")
        return
    }
    sb.append("[")
    if (indent) {
        sb.append("\n")
    }
    for (i in 0..items.size) {
        if (indent) {
            appendJsonIndent(sb, level + 1)
        }
        appendJsonNode(sb, items[i], indent, level + 1)
        if (i + 1 < items.size) {
            sb.append(",")
        }
        if (indent) {
            sb.append("\n")
        }
    }
    if (indent) {
        appendJsonIndent(sb, level)
    }
    sb.append("]")
}

func appendJsonObjectNode(sb: StringBuilder, entries: ArrayList<(String, JsonNode)>, indent: Bool, level: Int64): Unit {
    if (entries.size == 0) {
        sb.append("{}")
        return
    }
    sb.append("{")
    if (indent) {
        sb.append("\n")
    }
    for (i in 0..entries.size) {
        if (indent) {
            appendJsonIndent(sb, level + 1)
        }
        sb.append(jsonEscapeString(entries[i][0]))
        if (indent) {
            sb.append(": ")
        } else {
            sb.append(":")
        }
        appendJsonNode(sb, entries[i][1], indent, level + 1)
        if (i + 1 < entries.size) {
            sb.append(",")
        }
        if (indent) {
            sb.append("\n")
        }
    }
    if (indent) {
        appendJsonIndent(sb, level)
    }
    sb.append("}")
}

func appendJsonNode(sb: StringBuilder, node: JsonNode, indent: Bool, level: Int64): Unit {
    match (node) {
        case JsonNull => sb.append("null")
        case JsonBool(flag) =>
            if (flag) {
                sb.append("true")
            } else {
                sb.append("false")
            }
        case JsonNumber(number) => sb.append(number)
        case JsonString(text) => sb.append(jsonEscapeString(text))
        case JsonArray(items) => appendJsonArrayNode(sb, items, indent, level)
        case JsonObject(entries) => appendJsonObjectNode(sb, entries, indent, level)
    }
}

func jsonNodeToAny(node: JsonNode): Any {
    match (node) {
        case JsonNull => return ()
        case JsonBool(value) => return value
        case JsonNumber(text) => return Float64.parse(text)
        case JsonString(text) => return text
        case JsonArray(items) =>
            let out = ArrayList<Any>()
            for (item in items) {
                out.add(jsonNodeToAny(item))
            }
            return out.toArray()
        case JsonObject(entries) =>
            let map = HashMap<String, Any>()
            for (entry in entries) {
                map.add(entry[0], jsonNodeToAny(entry[1]))
            }
            return map
    }
}

func jsonNodeToString(node: JsonNode, indent: Bool, level: Int64): String {
    let sb = StringBuilder()
    appendJsonNode(sb, node, indent, level)
    return sb.toString()
}

func jsonArrayOf(nodes: Array<JsonNode>): JsonNode {
    let items = ArrayList<JsonNode>()
    for (node in nodes) {
        items.add(node)
    }
    return JsonArray(items)
}

func jsonObjectOf(pairs: Array<(String, JsonNode)>): JsonNode {
    let entries = ArrayList<(String, JsonNode)>()
    for (pair in pairs) {
        entries.add(pair)
    }
    return JsonObject(entries)
}

func jsonSortedObject(pairs: ArrayList<(String, JsonNode)>): JsonNode {
    sort(pairs, lessThan: {left: (String, JsonNode), right: (String, JsonNode) => left[0] < right[0]})
    return JsonObject(pairs)
}

func valueToJsonNode(value: Any): JsonNode {
    match (value) {
        case node: JsonNode => node
        case text: String => JsonString(text)
        case flag: Bool => JsonBool(flag)
        case number: Int64 => JsonNumber(number.toString())
        case number: Int32 => JsonNumber(number.toString())
        case number: Int16 => JsonNumber(number.toString())
        case number: Int8 => JsonNumber(number.toString())
        case number: UInt64 => JsonNumber(number.toString())
        case number: UInt32 => JsonNumber(number.toString())
        case number: UInt16 => JsonNumber(number.toString())
        case number: UInt8 => JsonNumber(number.toString())
        case number: Float64 => JsonNumber(formatJsonFloat(number))
        case number: Float32 => JsonNumber(formatJsonFloat(Float64(number)))
        case number: Rune => JsonString(number.toString())
        case time: DateTime => JsonString(time.toString())
        case items: Array<String> =>
            let nodes = Array<JsonNode>(items.size, repeat: JsonNull)
            for (i in 0..items.size) {
                nodes[i] = JsonString(items[i])
            }
            jsonArrayOf(nodes)
        case items: Array<Int64> =>
            let nodes = Array<JsonNode>(items.size, repeat: JsonNull)
            for (i in 0..items.size) {
                nodes[i] = JsonNumber(items[i].toString())
            }
            jsonArrayOf(nodes)
        case items: Array<UInt64> =>
            let nodes = Array<JsonNode>(items.size, repeat: JsonNull)
            for (i in 0..items.size) {
                nodes[i] = JsonNumber(items[i].toString())
            }
            jsonArrayOf(nodes)
        case items: Array<Float64> =>
            let nodes = Array<JsonNode>(items.size, repeat: JsonNull)
            for (i in 0..items.size) {
                nodes[i] = JsonNumber(formatJsonFloat(items[i]))
            }
            jsonArrayOf(nodes)
        case items: Array<Bool> =>
            let nodes = Array<JsonNode>(items.size, repeat: JsonNull)
            for (i in 0..items.size) {
                nodes[i] = JsonBool(items[i])
            }
            jsonArrayOf(nodes)
        case map: HashMap<String, String> =>
            let pairs = ArrayList<(String, JsonNode)>()
            for (pair in map) {
                pairs.add((pair[0], JsonString(pair[1])))
            }
            jsonSortedObject(pairs)
        case map: HashMap<String, Array<String>> =>
            let pairs = ArrayList<(String, JsonNode)>()
            for (pair in map) {
                pairs.add((pair[0], valueToJsonNode(pair[1])))
            }
            jsonSortedObject(pairs)
        case map: HashMap<String, Any> =>
            let pairs = ArrayList<(String, JsonNode)>()
            for (pair in map) {
                pairs.add((pair[0], valueToJsonNode(pair[1])))
            }
            jsonSortedObject(pairs)
        case info: AddressInfo =>
            jsonObjectOf([
                ("address", JsonString(info.address)),
                ("street", JsonString(info.street)),
                ("unit", JsonString(info.unit)),
                ("city", JsonString(info.city)),
                ("state", JsonString(info.state)),
                ("zip", JsonString(info.zip)),
                ("country", JsonString(info.country)),
                ("latitude", JsonNumber(formatJsonFloat(info.latitude))),
                ("longitude", JsonNumber(formatJsonFloat(info.longitude)))
            ])
        case info: JobInfo =>
            jsonObjectOf([
                ("company", JsonString(info.company)),
                ("title", JsonString(info.title)),
                ("descriptor", JsonString(info.descriptor)),
                ("level", JsonString(info.level))
            ])
        case info: CreditCardInfo =>
            jsonObjectOf([
                ("type", JsonString(info.cardType)),
                ("number", JsonString(info.number)),
                ("exp", JsonString(info.exp)),
                ("cvv", JsonString(info.cvv))
            ])
        case info: ContactInfo =>
            jsonObjectOf([
                ("phone", JsonString(info.phone)),
                ("email", JsonString(info.email))
            ])
        case info: PersonInfo =>
            jsonObjectOf([
                ("first_name", JsonString(info.firstName)),
                ("last_name", JsonString(info.lastName)),
                ("gender", JsonString(info.gender)),
                ("age", JsonNumber(info.age.toString())),
                ("ssn", JsonString(info.ssn)),
                ("hobby", JsonString(info.hobby)),
                ("job", valueToJsonNode(info.job)),
                ("address", valueToJsonNode(info.address)),
                ("contact", valueToJsonNode(info.contact)),
                ("credit_card", valueToJsonNode(info.creditCard))
            ])
        case info: BookInfo =>
            jsonObjectOf([
                ("title", JsonString(info.title)),
                ("author", JsonString(info.author)),
                ("genre", JsonString(info.genre))
            ])
        case info: CarInfo =>
            jsonObjectOf([
                ("type", JsonString(info.carType)),
                ("fuel", JsonString(info.fuel)),
                ("transmission", JsonString(info.transmission)),
                ("brand", JsonString(info.brand)),
                ("model", JsonString(info.model)),
                ("year", JsonNumber(info.year.toString()))
            ])
        case info: MovieInfo =>
            jsonObjectOf([
                ("name", JsonString(info.name)),
                ("genre", JsonString(info.genre))
            ])
        case info: SongInfo =>
            jsonObjectOf([
                ("name", JsonString(info.name)),
                ("artist", JsonString(info.artist)),
                ("genre", JsonString(info.genre))
            ])
        case info: AlbumInfo =>
            jsonObjectOf([
                ("name", JsonString(info.name)),
                ("genre", JsonString(info.genre)),
                ("label", JsonString(info.label))
            ])
        case info: CurrencyInfo =>
            jsonObjectOf([
                ("short", JsonString(info.short)),
                ("long", JsonString(info.long))
            ])
        case info: ProductInfo =>
            jsonObjectOf([
                ("name", JsonString(info.name)),
                ("description", JsonString(info.description)),
                ("categories", valueToJsonNode(info.categories)),
                ("price", JsonNumber(formatJsonFloat(info.price))),
                ("features", valueToJsonNode(info.features)),
                ("color", JsonString(info.color)),
                ("material", JsonString(info.material)),
                ("upc", JsonString(info.upc)),
                ("audience", valueToJsonNode(info.audience)),
                ("dimension", JsonString(info.dimension)),
                ("use_case", JsonString(info.useCase)),
                ("benefit", JsonString(info.benefit)),
                ("suffix", JsonString(info.suffix))
            ])
        case printable: ToString => JsonString(printable.toString())
        case _ => JsonNull
    }
}

func valueToOutputJsonNode(value: Any, outputKind: String): JsonNode {
    match (value) {
        case text: String =>
            if (outputKind == "[]byte") {
                try {
                    return jsonParse(text)
                } catch (e: IllegalArgumentException) {
                    return JsonString(text)
                }
            }
            return JsonString(text)
        case _ => return valueToJsonNode(value)
    }
}

func anyToPlainString(value: Any): String {
    match (value) {
        case text: String => return text
        case flag: Bool =>
            if (flag) {
                return "true"
            }
            return "false"
        case number: Int64 => return number.toString()
        case number: Int32 => return number.toString()
        case number: Int16 => return number.toString()
        case number: Int8 => return number.toString()
        case number: UInt64 => return number.toString()
        case number: UInt32 => return number.toString()
        case number: UInt16 => return number.toString()
        case number: UInt8 => return number.toString()
        case number: Float64 => return formatJsonFloat(number)
        case number: Float32 => return formatJsonFloat(Float64(number))
        case time: DateTime => return time.toString()
        case _ => ()
    }
    return jsonNodeToString(valueToJsonNode(value), false, 0)
}

func addJsonParamValue(params: MapParams, key: String, node: JsonNode): Unit {
    match (node) {
        case JsonString(text) => params.add(key, text)
        case JsonNumber(number) => params.add(key, number)
        case JsonBool(flag) => params.add(key, if (flag) { "true" } else { "false" })
        case JsonArray(items) =>
            for (item in items) {
                addJsonParamValue(params, key, item)
            }
        case JsonObject(_) => params.add(key, jsonNodeToString(node, false, 0))
        case JsonNull => ()
    }
}

/// @throws IllegalArgumentException when [text] is not a valid field JSON object
func parseFieldJson(text: String): Field {
    let node = jsonParse(text)
    match (node) {
        case JsonObject(entries) =>
            let params = newMapParams()
            var fieldName = ""
            var functionName = ""
            for (entry in entries) {
                let key = entry[0]
                let value = entry[1]
                if (key == "name") {
                    fieldName = match (value) {
                        case JsonString(s) => s
                        case _ => ""
                    }
                } else if (key == "function") {
                    functionName = match (value) {
                        case JsonString(s) => s
                        case _ => ""
                    }
                } else if (key == "params") {
                    match (value) {
                        case JsonObject(paramEntries) =>
                            for (pair in paramEntries) {
                                addJsonParamValue(params, pair[0], pair[1])
                            }
                        case JsonNull => ()
                        case _ => throw IllegalArgumentException("invalid field params")
                    }
                }
            }
            return Field(name: fieldName, function: functionName, params: params)
        case _ => throw IllegalArgumentException("invalid field json")
    }
}
