package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.HashMap

// Shared helpers and fixtures used across the test package.

func testInfoOf(option: ?Info): Info {
    return match (option) {
        case Some(value) => value
        case None => Info()
    }
}

func testGenerateOf(info: Info): GenerateFunc {
    return match (info.generate) {
        case Some(value) => value
        case None => {_f, _m, _i => "missing"}
    }
}

func testAnyAsString(value: Any): String {
    return match (value) {
        case text: String => text
        case _ => ""
    }
}

func testAnyAsAddressInfo(value: Any): AddressInfo {
    return match (value) {
        case info: AddressInfo => info
        case _ => AddressInfo("", "", "", "", "", "", "", 0.0, 0.0)
    }
}

func testAnyAsField(value: Any): Field {
    return match (value) {
        case field: Field => field
        case _ => Field()
    }
}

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

func testError<T>(action: () -> T): String {
    try {
        let _ = action()
    } catch (e: IllegalArgumentException) {
        return e.message
    }
    return ""
}

func testUnwrap<T>(value: ?T, fallback: T): T {
    match (value) {
        case Some(item) => return item
        case None => return fallback
    }
}

func testAnyAsMap(value: Any): HashMap<String, Any> {
    match (value) {
        case map: HashMap<String, Any> => return map
        case _ => return HashMap<String, Any>()
    }
}

func testOptionalTokenParams(kind: String, value: String): MapParams {
    let params = newMapParams()
    params.add(kind, value)
    return params
}
