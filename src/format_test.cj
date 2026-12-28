package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.convert.Parsable
import std.unittest.*
import std.unittest.testmacro.*

// Tests for the CSV/JSON/XML/SQL/FixedWidth generators and the shared JSON
// value helpers (src/json_value.cj, csv.cj, json.cj, xml.cj, sql.cj,
// fixed_width.cj, format_options.cj, format_common.cj).

class FormatPrintable <: ToString {
    public func toString(): String {
        return "printed"
    }
}

class FormatPlain {}

func formatMapFixture(): HashMap<String, String> {
    let map = HashMap<String, String>()
    map.add("z", "1")
    map.add("a", "2")
    return map
}

func formatStringsFixture(): Array<String> {
    return ["b", "a"]
}

func formatIntsFixture(): Array<Int64> {
    return [1, 2]
}

func formatEmptyMapFixture(): HashMap<String, String> {
    return HashMap<String, String>()
}

func formatEmptyArrayFixture(): Array<String> {
    return Array<String>()
}

func formatIdNameFields(): Array<Field> {
    return [Field(name: "id", function: "autoincrement"), Field(name: "name", function: "tfmt_plain")]
}

func formatIdFields(): Array<Field> {
    return [Field(name: "id", function: "autoincrement")]
}

func registerFormatFixtures(): Unit {
    addFuncLookup("tfmt_plain", Info(output: "string", generate: Some({_f, _m, _i => "hello"})))
    addFuncLookup("tfmt_comma", Info(output: "string", generate: Some({_f, _m, _i => "a,b"})))
    addFuncLookup("tfmt_quote", Info(output: "string", generate: Some({_f, _m, _i => "a\"b"})))
    addFuncLookup("tfmt_space", Info(output: "string", generate: Some({_f, _m, _i => " lead"})))
    addFuncLookup("tfmt_tab", Info(output: "string", generate: Some({_f, _m, _i => "\tlead"})))
    addFuncLookup("tfmt_dot", Info(output: "string", generate: Some({_f, _m, _i => "\\."})))
    addFuncLookup("tfmt_newline", Info(output: "string", generate: Some({_f, _m, _i => "a\nb"})))
    addFuncLookup("tfmt_squote", Info(output: "string", generate: Some({_f, _m, _i => "O'Brien"})))
    addFuncLookup("tfmt_escape", Info(output: "string", generate: Some({_f, _m, _i => "a<b>&\"'\t\n\r"})))
    addFuncLookup("tfmt_int", Info(output: "int", generate: Some({_f, _m, _i => 42})))
    addFuncLookup("tfmt_uint", Info(output: "uint", generate: Some({_f, _m, _i => 7u64})))
    addFuncLookup("tfmt_bool", Info(output: "bool", generate: Some({_f, _m, _i => true})))
    addFuncLookup("tfmt_float", Info(output: "float64", generate: Some({_f, _m, _i => 3.5})))
    addFuncLookup("tfmt_time", Info(output: "time", generate: Some({f, _m, _i => f.pastDate()})))
    addFuncLookup("tfmt_null", Info(output: "object", generate: Some({_f, _m, _i => formatNullFixture()})))
    addFuncLookup("tfmt_empty_obj", Info(output: "object", generate: Some({_f, _m, _i => formatEmptyMapFixture()})))
    addFuncLookup("tfmt_empty_arr", Info(output: "[]string", generate: Some({_f, _m, _i => formatEmptyArrayFixture()})))
    addFuncLookup("tfmt_strs", Info(output: "[]string", generate: Some({_f, _m, _i => formatStringsFixture()})))
    addFuncLookup("tfmt_ints", Info(output: "[]int", generate: Some({_f, _m, _i => formatIntsFixture()})))
    addFuncLookup("tfmt_map", Info(output: "map[string]string", generate: Some({_f, _m, _i => formatMapFixture()})))
    addFuncLookup("tfmt_bytes_obj", Info(output: "[]byte", generate: Some({_f, _m, _i => "{\"k\":1}"})))
    addFuncLookup("tfmt_bytes_null", Info(output: "[]byte", generate: Some({_f, _m, _i => "null"})))
    addFuncLookup("tfmt_bytes_str", Info(output: "[]byte", generate: Some({_f, _m, _i => "\"hi\""})))
    addFuncLookup("tfmt_bytes_num", Info(output: "[]byte", generate: Some({_f, _m, _i => "42"})))
    addFuncLookup("tfmt_bytes_bool", Info(output: "[]byte", generate: Some({_f, _m, _i => "true"})))
    addFuncLookup("tfmt_bytes_bad", Info(output: "[]byte", params: [Param(field: "x", paramType: "string", defaultValue: "1")], generate: Some({_f, _m, _i => "not json"})))
    addFuncLookup("tfmt_bytes_squote", Info(output: "[]byte", generate: Some({_f, _m, _i => "it's"})))
    addFuncLookup("tfmt_string_num", Info(output: "string", generate: Some({_f, _m, _i => 5})))
    addFuncLookup("tfmt_no_gen", Info(display: "No Gen", params: [Param(field: "x", paramType: "string", defaultValue: "1")]))
}

func formatNullFixture(): JsonNode {
    return JsonNull
}

func testFormatInt64(value: Any): Int64 {
    return match (value) {
        case item: Int64 => item
        case _ => -1
    }
}

func testFormatUInt64(value: Any): UInt64 {
    return match (value) {
        case item: UInt64 => item
        case _ => 0u64
    }
}

func testFormatFloat64(value: Any): Float64 {
    return match (value) {
        case item: Float64 => item
        case _ => -1.0
    }
}

func testFormatFloat32(value: Any): Float32 {
    return match (value) {
        case item: Float32 => item
        case _ => -1.0
    }
}

func testFormatBool(value: Any): Bool {
    return match (value) {
        case item: Bool => item
        case _ => false
    }
}

func testFormatStringArray(value: Any): Array<String> {
    return match (value) {
        case item: Array<String> => item
        case _ => Array<String>()
    }
}

func testFormatIntArray(value: Any): Array<Int64> {
    return match (value) {
        case item: Array<Int64> => item
        case _ => Array<Int64>()
    }
}

func testFormatTeamMap(value: Any): HashMap<String, Array<String>> {
    return match (value) {
        case item: HashMap<String, Array<String>> => item
        case _ => HashMap<String, Array<String>>()
    }
}

@Test
class FormatTest {
    @TestCase
    func testCsvBasicAndDelimiters(): Unit {
        registerFormatFixtures()
        let fields = formatIdNameFields()
        let f = Faker(7001)
        @Expect(f.csv(options: CSVOptions(delimiter: ";", rowCount: 2, fields: fields)), "id;name\n1;hello\n2;hello\n")
        let delimiters = ["", ",", ";", "\t", "TaB", "tab"]
        let expected = ["id,name\n1,hello\n2,hello\n", "id,name\n1,hello\n2,hello\n", "id;name\n1;hello\n2;hello\n", "id\tname\n1\thello\n2\thello\n", "id\tname\n1\thello\n2\thello\n", "id\tname\n1\thello\n2\thello\n"]
        for (i in 0..delimiters.size) {
            let opts = CSVOptions(delimiter: delimiters[i], rowCount: 2, fields: fields)
            @Expect(f.csv(options: opts), expected[i])
            @Expect(opts.delimiter, delimiters[i])
        }
        let random = f.csv()
        @Assert(random.contains("\n"))
        @Assert(random.endsWith("\n"))
        @Expect(random.split("\n").size - 1 >= 2, true)
    }

    @TestCase
    func testCsvQuoting(): Unit {
        registerFormatFixtures()
        let fields = [
            Field(name: "h,1", function: "tfmt_plain"),
            Field(name: "q", function: "tfmt_quote"),
            Field(name: "s", function: "tfmt_space"),
            Field(name: "t", function: "tfmt_tab"),
            Field(name: "d", function: "tfmt_dot"),
            Field(name: "n", function: "tfmt_newline"),
            Field(name: "semi", function: "tfmt_comma")
        ]
        let got = Faker(7002).csv(options: CSVOptions(delimiter: ";", rowCount: 1, fields: fields))
        let want = "h,1;q;s;t;d;n;semi\nhello;\"a\"\"b\";\" lead\";\"\tlead\";\"\\.\";\"a\nb\";a,b\n"
        @Expect(got, want)
        let commaFields = [Field(name: "c", function: "tfmt_comma"), Field(name: "q", function: "tfmt_quote")]
        @Expect(Faker(7002).csv(options: CSVOptions(rowCount: 1, fields: commaFields)), "c,q\n\"a,b\",\"a\"\"b\"\n")
        let colonFields = [Field(name: "x", function: "tfmt_comma")]
        @Expect(Faker(7002).csv(options: CSVOptions(delimiter: ";", rowCount: 1, fields: colonFields)), "x\na,b\n")
    }

    @TestCase
    func testCsvErrorsAndBytes(): Unit {
        registerFormatFixtures()
        let f = Faker(7003)
        var thrown = 0
        try {
            f.csv(options: CSVOptions(delimiter: "|", rowCount: 1, fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid delimiter type")
        }
        try {
            f.csv(options: CSVOptions(rowCount: 1))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must pass fields in order to build json object(s)")
        }
        try {
            f.csv(options: CSVOptions(fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must have row count")
        }
        try {
            f.csv(options: CSVOptions(rowCount: 1, fields: [Field(name: "a", function: "nope")]))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid function, nope does not exist")
        }
        try {
            f.csv(options: CSVOptions(rowCount: 1, fields: [Field(name: "a", function: "tfmt_no_gen")]))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "lookup No Gen has no generator")
        }
        @Expect(thrown, 5)
        let fields = [
            Field(name: "n", function: "tfmt_bytes_null"),
            Field(name: "s", function: "tfmt_bytes_str"),
            Field(name: "u", function: "tfmt_bytes_num"),
            Field(name: "b", function: "tfmt_bytes_bool"),
            Field(name: "o", function: "tfmt_bytes_obj"),
            Field(name: "bad", function: "tfmt_bytes_bad")
        ]
        @Expect(Faker(7004).csv(options: CSVOptions(rowCount: 1, fields: fields)), "n,s,u,b,o,bad\n<nil>,hi,42,true,\"{\"\"k\"\":1}\",not json\n")
    }

    @TestCase
    func testCsvLookupEntry(): Unit {
        registerFormatFixtures()
        let info = testInfoOf(getFuncLookup("csv"))
        let params = newMapParams()
        params.add("delimiter", ";")
        params.add("rowcount", "2")
        params.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        params.add("fields", "{\"name\":\"name\",\"function\":\"tfmt_plain\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7005), info, params)), "id;name\n1;hello\n2;hello\n")
        let nested = newMapParams()
        nested.add("rowcount", "1")
        nested.add("fields", "{\"name\":\"rec\",\"function\":\"json\",\"params\":{\"type\":\"object\",\"fields\":[{\"name\":\"id\",\"function\":\"autoincrement\"},{\"name\":\"name\",\"function\":\"tfmt_plain\"}]}}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7005), info, nested)), "rec\n\"{\"\"id\"\":1,\"\"name\"\":\"\"hello\"\"}\"\n")
        let defaults = newMapParams()
        defaults.add("rowcount", "1")
        defaults.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7005), info, defaults)), "id\n1\n")
        var threw = false
        try {
            callLookupGenerate(Faker(7005), info, newMapParams())
        } catch (e: IllegalArgumentException) {
            threw = true
            @Expect(e.message, "could not find field: fields")
        }
        @Assert(threw)
    }

    @TestCase
    func testJsonObjectAndArray(): Unit {
        registerFormatFixtures()
        let fields = formatIdNameFields()
        let f = Faker(7010)
        @Expect(f.json(options: JSONOptions(jsonType: "object", fields: fields)), "{\"id\":1,\"name\":\"hello\"}")
        @Expect(f.json(options: JSONOptions(jsonType: "object", indent: true, fields: fields)), "{\n    \"id\": 1,\n    \"name\": \"hello\"\n}")
        @Expect(f.json(options: JSONOptions(jsonType: "array", rowCount: 2, fields: fields)), "[{\"id\":1,\"name\":\"hello\"},{\"id\":2,\"name\":\"hello\"}]")
        let indented = f.json(options: JSONOptions(jsonType: "array", rowCount: 2, indent: true, fields: fields))
        @Expect(indented, "[\n    {\n        \"id\": 1,\n        \"name\": \"hello\"\n    },\n    {\n        \"id\": 2,\n        \"name\": \"hello\"\n    }\n]")
        let single = f.json(options: JSONOptions(jsonType: "object", rowCount: 0, fields: formatIdFields()))
        @Expect(single, "{\"id\":1}")
    }

    @TestCase
    func testJsonValuesAndNested(): Unit {
        registerFormatFixtures()
        let fields = [
            Field(name: "i", function: "tfmt_int"),
            Field(name: "u", function: "tfmt_uint"),
            Field(name: "b", function: "tfmt_bool"),
            Field(name: "fl", function: "tfmt_float"),
            Field(name: "nul", function: "tfmt_null"),
            Field(name: "eo", function: "tfmt_empty_obj"),
            Field(name: "ea", function: "tfmt_empty_arr"),
            Field(name: "nums", function: "tfmt_ints"),
            Field(name: "m", function: "tfmt_map"),
            Field(name: "strs", function: "tfmt_strs")
        ]
        let compact = "{\"i\":42,\"u\":7,\"b\":true,\"fl\":3.5,\"nul\":null,\"eo\":{},\"ea\":[],\"nums\":[1,2],\"m\":{\"a\":\"2\",\"z\":\"1\"},\"strs\":[\"b\",\"a\"]}"
        @Expect(Faker(7011).json(options: JSONOptions(jsonType: "object", fields: fields)), compact)
        let pretty = Faker(7011).json(options: JSONOptions(jsonType: "object", indent: true, fields: [Field(name: "nums", function: "tfmt_ints"), Field(name: "m", function: "tfmt_map")]))
        @Expect(pretty, "{\n    \"nums\": [\n        1,\n        2\n    ],\n    \"m\": {\n        \"a\": \"2\",\n        \"z\": \"1\"\n    }\n}")
        let nestedParams = newMapParams()
        nestedParams.add("type", "object")
        nestedParams.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        nestedParams.add("fields", "{\"name\":\"name\",\"function\":\"tfmt_plain\"}")
        let nested = Faker(7011).json(options: JSONOptions(jsonType: "object", fields: [Field(name: "rec", function: "json", params: nestedParams)]))
        @Expect(nested, "{\"rec\":{\"id\":1,\"name\":\"hello\"}}")
        let addr = Faker(7011).json(options: JSONOptions(jsonType: "object", indent: true, fields: [Field(name: "a", function: "address")]))
        @Assert(addr.startsWith("{\n    \"a\": {\n        \"address\": \""))
        @Assert(addr.endsWith("\n    }\n}"))
    }

    @TestCase
    func testJsonErrorsRandomAndLookup(): Unit {
        registerFormatFixtures()
        let f = Faker(7012)
        var thrown = 0
        try {
            f.json(options: JSONOptions(jsonType: "bad", fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid type, must be array or object")
        }
        try {
            f.json(options: JSONOptions(jsonType: "object"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must pass fields in order to build json object(s)")
        }
        try {
            f.json(options: JSONOptions(jsonType: "array", fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must have row count")
        }
        @Expect(thrown, 3)
        let random = f.json()
        @Assert(random.startsWith("{") || random.startsWith("["))
        let parsed = jsonParse(random)
        @Assert(jsonNodeToString(parsed, false, 0).size > 0)
        let info = testInfoOf(getFuncLookup("json"))
        let params = newMapParams()
        params.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7012), info, params)), "{\"id\":1}")
        let arrParams = newMapParams()
        arrParams.add("type", "array")
        arrParams.add("rowcount", "2")
        arrParams.add("indent", "true")
        arrParams.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7012), info, arrParams)), "[\n    {\n        \"id\": 1\n    },\n    {\n        \"id\": 2\n    }\n]")
    }

    @TestCase
    func testXmlSingleAndArray(): Unit {
        registerFormatFixtures()
        let fields = formatIdNameFields()
        let f = Faker(7020)
        @Expect(f.xml(options: XMLOptions(xmlType: "single", fields: fields)), "<xml><id>1</id><name>hello</name></xml>")
        @Expect(f.xml(options: XMLOptions(xmlType: "single", indent: true, fields: fields)), "<xml>\n    <id>1</id>\n    <name>hello</name>\n</xml>")
        @Expect(f.xml(options: XMLOptions(xmlType: "array", rowCount: 2, rootElement: "list", recordElement: "item", fields: fields)), "<list><item><id>1</id><name>hello</name></item><item><id>2</id><name>hello</name></item></list>")
        @Expect(f.xml(options: XMLOptions(xmlType: "array", rowCount: 2, indent: true, fields: fields)), "<xml>\n    <record>\n        <id>1</id>\n        <name>hello</name>\n    </record>\n    <record>\n        <id>2</id>\n        <name>hello</name>\n    </record>\n</xml>")
        let defaults = f.xml(options: XMLOptions(xmlType: "array", rowCount: 1, rootElement: "", recordElement: "", fields: formatIdFields()))
        @Expect(defaults, "<xml><record><id>1</id></record></xml>")
    }

    @TestCase
    func testXmlValuesAndEscaping(): Unit {
        registerFormatFixtures()
        let escFields = [Field(name: "esc", function: "tfmt_escape")]
        @Expect(Faker(7021).xml(options: XMLOptions(xmlType: "single", fields: escFields)), "<xml><esc>a&lt;b&gt;&amp;&#34;&#39;&#x9;&#xA;&#xD;</esc></xml>")
        let fields = [
            Field(name: "id", function: "autoincrement"),
            Field(name: "nums", function: "tfmt_ints"),
            Field(name: "m", function: "tfmt_map"),
            Field(name: "b", function: "tfmt_bool"),
            Field(name: "fl", function: "tfmt_float"),
            Field(name: "nul", function: "tfmt_null"),
            Field(name: "eo", function: "tfmt_empty_obj"),
            Field(name: "ea", function: "tfmt_empty_arr")
        ]
        @Expect(Faker(7021).xml(options: XMLOptions(xmlType: "single", fields: fields)), "<xml><id>1</id><nums><value>1</value><value>2</value></nums><m><a>2</a><z>1</z></m><b>true</b><fl>3.5</fl></xml>")
        let nestedParams = newMapParams()
        nestedParams.add("type", "object")
        nestedParams.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        nestedParams.add("fields", "{\"name\":\"name\",\"function\":\"tfmt_plain\"}")
        let nested = Faker(7021).xml(options: XMLOptions(xmlType: "single", fields: [Field(name: "rec", function: "json", params: nestedParams)]))
        @Expect(nested, "<xml><rec><id>1</id><name>hello</name></rec></xml>")
        let addr = Faker(7021).xml(options: XMLOptions(xmlType: "single", fields: [Field(name: "a", function: "address")]))
        @Assert(addr.startsWith("<xml><a><address>"))
        @Assert(addr.endsWith("</longitude></a></xml>"))
    }

    @TestCase
    func testXmlErrorsRandomAndLookup(): Unit {
        registerFormatFixtures()
        let f = Faker(7022)
        var thrown = 0
        try {
            f.xml(options: XMLOptions(xmlType: "bad", fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid type, must be array or object")
        }
        try {
            f.xml(options: XMLOptions(xmlType: "single"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must pass fields in order to build json object(s)")
        }
        try {
            f.xml(options: XMLOptions(xmlType: "array", fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must have row count")
        }
        @Expect(thrown, 3)
        let random = f.xml()
        @Assert(random.startsWith("<") && random.endsWith(">"))
        let info = testInfoOf(getFuncLookup("xml"))
        let params = newMapParams()
        params.add("type", "single")
        params.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7022), info, params)), "<xml><id>1</id></xml>")
        let arrParams = newMapParams()
        arrParams.add("type", "array")
        arrParams.add("rowcount", "1")
        arrParams.add("rootelement", "r")
        arrParams.add("recordelement", "e")
        arrParams.add("indent", "true")
        arrParams.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7022), info, arrParams)), "<r>\n    <e>\n        <id>1</id>\n    </e>\n</r>")
    }

    @TestCase
    func testSqlBasics(): Unit {
        registerFormatFixtures()
        let fields = [
            Field(name: "id", function: "autoincrement"),
            Field(name: "name", function: "tfmt_squote"),
            Field(name: "i", function: "tfmt_int"),
            Field(name: "b", function: "tfmt_bool"),
            Field(name: "fl", function: "tfmt_float"),
            Field(name: "data", function: "tfmt_bytes_squote"),
            Field(name: "raw", function: "tfmt_bytes_obj")
        ]
        let got = Faker(7030).sql(SQLOptions(table: "t", count: 2, fields: fields))
        @Expect(got, "INSERT INTO t (id, name, i, b, fl, data, raw) VALUES (1, 'O''Brien', 42, true, 3.5, 'it''s', '{\"k\":1}'),(2, 'O''Brien', 42, true, 3.5, 'it''s', '{\"k\":1}');")
        let one = Faker(7030).sql(SQLOptions(table: "t", count: 1, fields: [Field(name: "s", function: "tfmt_string_num")]))
        @Expect(one, "INSERT INTO t (s) VALUES ('5');")
        let structured = Faker(7030).sql(SQLOptions(table: "t", count: 1, fields: [Field(name: "strs", function: "tfmt_strs"), Field(name: "m", function: "tfmt_map")]))
        @Expect(structured, "INSERT INTO t (strs, m) VALUES ('[\"b\",\"a\"]', '{\"a\":\"2\",\"z\":\"1\"}');")
    }

    @TestCase
    func testSqlTimeStructAndLookup(): Unit {
        registerFormatFixtures()
        let timed = Faker(7031).sql(SQLOptions(table: "events", count: 1, fields: [Field(name: "t", function: "tfmt_time")]))
        @Assert(timed.startsWith("INSERT INTO events (t) VALUES ('"))
        @Assert(timed.endsWith("');"))
        @Assert(timed.size > 40)
        let addr = Faker(7031).sql(SQLOptions(table: "a", count: 1, fields: [Field(name: "addr", function: "address")]))
        @Assert(addr.startsWith("INSERT INTO a (addr) VALUES ('{\"address\":\""))
        @Assert(addr.endsWith("}');"))
        let info = testInfoOf(getFuncLookup("sql"))
        let params = newMapParams()
        params.add("table", "people")
        params.add("count", "2")
        params.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        params.add("fields", "{\"name\":\"name\",\"function\":\"tfmt_plain\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7031), info, params)), "INSERT INTO people (id, name) VALUES (1, 'hello'),(2, 'hello');")
    }

    @TestCase
    func testSqlErrors(): Unit {
        registerFormatFixtures()
        let f = Faker(7032)
        var thrown = 0
        try {
            f.sql(SQLOptions(table: "", count: 1, fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must provide table name to generate SQL")
        }
        try {
            f.sql(SQLOptions(table: "t", count: 1))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must pass fields in order to generate SQL queries")
        }
        try {
            f.sql(SQLOptions(table: "t", fields: formatIdFields()))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "must have entry count")
        }
        try {
            f.sql(SQLOptions(table: "t", count: 1, fields: [Field(name: "a", function: "nope")]))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid function, nope does not exist")
        }
        try {
            f.sql(SQLOptions(table: "t", count: 1, fields: [Field(name: "a", function: "tfmt_no_gen")]))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "lookup No Gen has no generator")
        }
        @Expect(thrown, 5)
        let info = testInfoOf(getFuncLookup("sql"))
        try {
            callLookupGenerate(f, info, newMapParams())
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: table")
        }
        @Expect(thrown, 6)
    }

    @TestCase
    func testFixedWidthPaddingAndAutoincrement(): Unit {
        let f = Faker(7040)
        let padded = f.fixedWidth(options: FixedWidthOptions(rowCount: 2, fields: [
            Field(name: "Name", function: "Zoë"),
            Field(name: "City", function: "Oslo"),
            Field(name: "Note", function: "  ")
        ]))
        @Expect(padded, "Name     City     Note\nZoë      Oslo\nZoë      Oslo")
        let auto = f.fixedWidth(options: FixedWidthOptions(rowCount: 3, fields: [Field(name: "id", function: "autoincrement"), Field(name: "unit", function: "Oslo")]))
        @Expect(auto, "id     unit\n1      Oslo\n2      Oslo\n3      Oslo")
        let noHeader = f.fixedWidth(options: FixedWidthOptions(rowCount: 2, fields: [Field(name: "", function: "hello")]))
        @Expect(noHeader, "hello\nhello")
        let zeroRows = f.fixedWidth(options: FixedWidthOptions(rowCount: 0, fields: [Field(name: "x", function: "Oslo")]))
        @Assert(zeroRows.startsWith("x\n"))
    }

    @TestCase
    func testFixedWidthValuesAndDefaults(): Unit {
        registerFormatFixtures()
        let f = Faker(7041)
        let mixed = f.fixedWidth(options: FixedWidthOptions(rowCount: 1, fields: [Field(name: "n", function: "tfmt_int"), Field(name: "s", function: "tfmt_plain")]))
        @Expect(mixed, "n      s\n42     hello")
        let template = f.fixedWidth(options: FixedWidthOptions(rowCount: 1, fields: [Field(name: "name", function: "{firstname} {lastname}")]))
        let tLines = template.split("\n")
        @Expect(tLines.size, 2)
        @Assert(tLines[1].contains(" "))
        let byDefault = f.fixedWidth()
        let lines = byDefault.split("\n")
        @Assert(lines.size >= 2 && lines.size <= 11)
        @Assert(lines[0].startsWith("Name"))
        @Assert(lines[0].contains("Email") && lines[0].contains("Password"))
        let options = FixedWidthOptions()
        let explicit = f.fixedWidth(options: options)
        @Expect(options.rowCount, 0)
        @Expect(options.fields.size, 0)
        @Assert(explicit.size > 0)
        let pwParams = newMapParams()
        pwParams.add("special", "false")
        pwParams.add("space", "false")
        pwParams.add("length", "8")
        let pw = f.fixedWidth(options: FixedWidthOptions(rowCount: 1, fields: [Field(name: "Password", function: "password", params: pwParams)]))
        let pwLines = pw.split("\n")
        @Expect(pwLines.size, 2)
        @Expect(pwLines[1].size, 8)
        let allowed = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        for (i in 0..pwLines[1].size) {
            @Assert(allowed.contains(pwLines[1][i..i + 1]))
        }
        let age = f.fixedWidth(options: FixedWidthOptions(rowCount: 1, fields: [Field(name: "Age", function: "{number:1,100}")]))
        let ageLines = age.split("\n")
        let ageValue = Int64.parse(ageLines[1])
        @Assert(ageValue >= 1 && ageValue <= 100)
    }

    @TestCase
    func testFixedWidthLookupAndErrors(): Unit {
        registerFormatFixtures()
        let info = testInfoOf(getFuncLookup("fixed_width"))
        let params = newMapParams()
        params.add("rowcount", "2")
        params.add("fields", "{\"name\":\"id\",\"function\":\"autoincrement\"}")
        params.add("fields", "{\"name\":\"name\",\"function\":\"tfmt_plain\"}")
        @Expect(testAnyAsString(callLookupGenerate(Faker(7042), info, params)), "id     name\n1      hello\n2      hello")
        var thrown = 0
        try {
            callLookupGenerate(Faker(7042), info, newMapParams())
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: fields")
        }
        try {
            Faker(7042).fixedWidth(options: FixedWidthOptions(rowCount: 1, fields: [Field(name: "a", function: "tfmt_no_gen")]))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "lookup No Gen has no generator")
        }
        @Expect(thrown, 2)
    }

    @TestCase
    func testFormatScalarWriters(): Unit {
        let sb = StringBuilder()
        sqlWriteValue(sb, "int", Int64(1))
        sqlWriteValue(sb, "int", Int32(2))
        sqlWriteValue(sb, "int", Int16(3))
        sqlWriteValue(sb, "int", Int8(4))
        sqlWriteValue(sb, "int", UInt64(5))
        sqlWriteValue(sb, "int", UInt32(6))
        sqlWriteValue(sb, "int", UInt16(7))
        sqlWriteValue(sb, "int", UInt8(8))
        sqlWriteValue(sb, "float", Float64(1.5))
        sqlWriteValue(sb, "float", Float32(0.5))
        sqlWriteValue(sb, "bool", false)
        sqlWriteValue(sb, "string", "plain")
        sqlWriteValue(sb, "other", "quoted")
        @Expect(sb.toString(), "123456781.50.5false'plain''quoted'")
        @Expect(csvFieldText("[]byte", Int64(5)), "5")
        @Expect(jsonNodeToString(valueToOutputJsonNode("not json", "[]byte"), false, 0), "\"not json\"")
        let xmlSb = StringBuilder()
        appendXmlNode(xmlSb, "b", JsonBool(false), false, 0)
        appendXmlNode(xmlSb, "z", JsonNull, false, 0)
        appendXmlNode(xmlSb, "n", JsonNumber("12"), false, 0)
        appendXmlNode(xmlSb, "s", JsonString("x"), false, 0)
        @Expect(xmlSb.toString(), "<b>false</b><n>12</n><s>x</s>")
        @Expect(jsonNodeToString(JsonBool(false), false, 0), "false")
    }
}
