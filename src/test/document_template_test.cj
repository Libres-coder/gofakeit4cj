package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.ArrayList
import std.collection.HashMap
import std.unittest.*
import std.unittest.testmacro.*

// Tests for the Go text/template subset (template_parser.cj, template_engine.cj,
// template_helpers.cj, template_funcs.cj, template_builtins.cj,
// template_faker_params.cj), the Markdown generator and the template lookup.

func testSmallNumber(kind: String): Any {
    if (kind == "int8") {
        return Int8(3)
    }
    if (kind == "int16") {
        return Int16(3)
    }
    if (kind == "int32") {
        return Int32(3)
    }
    if (kind == "uint8") {
        return UInt8(3)
    }
    if (kind == "uint16") {
        return UInt16(3)
    }
    if (kind == "uint32") {
        return UInt32(3)
    }
    if (kind == "uint64") {
        return UInt64(3)
    }
    if (kind == "float32") {
        return Float32(3.5)
    }
    if (kind == "float64") {
        return Float64(3.5)
    }
    if (kind == "int64") {
        return Int64(3)
    }
    return Int64(7)
}

func testTitleCase(input: String): String {
    let sb = StringBuilder()
    var first = true
    for (c in input.runes()) {
        if (c == r' ') {
            sb.append(c)
            first = true
        } else if (first && c >= r'a' && c <= r'z') {
            sb.append(Rune(UInt32(c) - UInt32(32)))
            first = false
        } else {
            sb.append(c)
            first = false
        }
    }
    return sb.toString()
}

func testBigUInt(): Any {
    return UInt64(Int64.Max) + 1u64
}

func testFloat64List(): Any {
    let values: Array<Float64> = [1.5, 2.5]
    return values
}

func testDocumentFuncs(): HashMap<String, TemplateFunc> {
    let funcs = HashMap<String, TemplateFunc>()
    funcs.add("title", {args: Array<Any> => testTitleCase(templateRequireString(args[0], "title", 0))})
    funcs.add("Small", {args: Array<Any> => testSmallNumber(templateRequireString(args[0], "Small", 0))})
    funcs.add("BigUInt", {_args: Array<Any> => testBigUInt()})
    funcs.add("Float64List", {_args: Array<Any> => testFloat64List()})
    return funcs
}

func testTemplateCatch(f: Faker, source: String): String {
    try {
        let _ = f.template(source)
    } catch (e: IllegalArgumentException) {
        return e.message
    }
    return ""
}

func testTemplateCatchOpts(f: Faker, source: String, options: TemplateOptions): String {
    try {
        let _ = f.template(source, options: options)
    } catch (e: IllegalArgumentException) {
        return e.message
    }
    return ""
}

func testAnyAsInt(value: Any): Int64 {
    match (value) {
        case number: Int64 => return number
        case _ => return -1
    }
}

func testAnyAsFloat(value: Any): Float64 {
    match (value) {
        case number: Float64 => return number
        case _ => return -1.0
    }
}

func testAnyAsBool(value: Any): Bool {
    match (value) {
        case flag: Bool => return flag
        case _ => return false
    }
}

func testAnyAsAnyArray(value: Any): Array<Any> {
    match (value) {
        case items: Array<Any> => return items
        case _ => return Array<Any>()
    }
}

func testIsUnit(value: Any): Bool {
    match (value) {
        case _: Unit => return true
        case _ => return false
    }
}

func testTemplateCallCatch(action: () -> Unit): String {
    try {
        action()
    } catch (e: IllegalArgumentException) {
        return e.message
    }
    return ""
}

func testPrintf(format: String, args: Array<Any>): String {
    let all = ArrayList<Any>()
    all.add(format)
    for (arg in args) {
        all.add(arg)
    }
    return templateFormatPrintf(all.toArray())
}

func testAnyMapOf(pairs: Array<(String, Any)>): HashMap<String, Any> {
    let map = HashMap<String, Any>()
    for (pair in pairs) {
        map.add(pair[0], pair[1])
    }
    return map
}

@Test
class DocumentTemplateTest {
    @TestCase
    func testTemplateBasicAndData(): Unit {
        let f = Faker(9301)
        @Expect(f.template("plain text"), "plain text")
        @Expect(f.template("{{FirstName}} {{LastName}}").split(" ").size, 2)
        let rendered = f.template("{{range IntRange 1 4}}{{FirstName}} {{LastName}}\\n{{end}}")
        @Assert(rendered.endsWith("\n"))
        let lines = rendered.split("\n")
        @Expect(lines.size - 1, 4)
        for (line in lines) {
            if (line.size > 0) {
                @Expect(line.split(" ").size, 2)
            }
        }
        @Expect(f.template("{{.Data}}", options: TemplateOptions(data: 42)), "42")
        @Expect(f.template("{{.Data}}"), "<no value>")
        let rows = f.template("{{range IntRange 1 (ToInt .Data)}}{{FirstName}} {{LastName}}\\n{{end}}", options: TemplateOptions(data: "5"))
        @Expect(rows.split("\n").size - 1, 5)
        @Expect(f.template("{{$.Data}}", options: TemplateOptions(data: "root")), "root")
        let first = Faker(9302).template("{{FirstName}}|{{LastName}}|{{Email}}")
        let second = Faker(9302).template("{{FirstName}}|{{LastName}}|{{Email}}")
        @Expect(first, second)
        @Expect(f.template("{{true}}/{{false}}/{{nil}}"), "true/false/<no value>")
        @Expect(f.template("{{-  \"x\" -}}"), "x")
        @Expect(f.template("a \n {{- \"b\" -}} \n c"), "abc")
        @Expect(f.template("a{{- \"b\"}}"), "ab")
        @Expect(f.template("{{/* comment */}}ok"), "ok")
        @Expect(f.template("{{ \"}}\" }}"), "}}")
        @Expect(f.template("{{ `raw}}` }}"), "raw}}")
        @Expect(f.template("{{ \"\\a\\b\\f\\v\\x41\\u0042\\U00000043\\101\\'\\\"\" }}"), "\u{07}\u{08}\u{0C}\u{0B}ABCA'\"")
    }

    @TestCase
    func testTemplateCustomFuncsAndPipes(): Unit {
        let f = Faker(9303)
        let opts = TemplateOptions(funcs: testDocumentFuncs(), data: "the go programming language")
        @Expect(f.template("{{printf \"%q\" (title .Data)}}", options: opts), "\"The Go Programming Language\"")
        @Expect(f.template("{{\"hello\" | ToUpper}}"), "HELLO")
        @Expect(f.template("{{$x := \"abc\"}}{{$x | ToUpper}}"), "ABC")
        @Expect(f.template("{{$y := 1}}{{$y = 2}}{{$y}}"), "2")
        @Expect(f.template("{{if .Funcs}}yes{{end}}", options: TemplateOptions(funcs: testDocumentFuncs())), "yes")
        let xs: Array<String> = ["x", "y"]
        let mapData = testAnyMapOf([("a", "b"), ("arr", xs)])
        @Expect(f.template("{{.Data.a}}", options: TemplateOptions(data: mapData)), "b")
        @Expect(f.template("{{.Data.zzz}}", options: TemplateOptions(data: mapData)), "<no value>")
        @Expect(testTemplateCatchOpts(f, "{{.Nope}}", TemplateOptions()).contains("can't evaluate field"), true)
        @Expect(testTemplateCatchOpts(f, "{{$.Data.a.b}}", TemplateOptions(data: mapData)).contains("can't evaluate field"), true)
    }

    @TestCase
    func testTemplateControlFlow(): Unit {
        let f = Faker(9304)
        let choose = "{{if eq .Data \"a\"}}A{{else if eq .Data \"b\"}}B{{else}}C{{end}}"
        @Expect(f.template(choose, options: TemplateOptions(data: "a")), "A")
        @Expect(f.template(choose, options: TemplateOptions(data: "b")), "B")
        @Expect(f.template(choose, options: TemplateOptions(data: "c")), "C")
        @Expect(f.template("{{if $x := .Data}}{{$x}}{{else}}no{{end}}", options: TemplateOptions(data: "v")), "v")
        @Expect(f.template("{{if $x := .Data}}{{$x}}{{else}}no{{end}}", options: TemplateOptions(data: "")), "no")
        @Expect(testTemplateCatch(f, "{{if $x = 2}}x{{end}}").contains("undefined variable"), true)
        @Expect(f.template("{{$x := 1}}{{if $x = 2}}{{$x}}{{end}}"), "2")
        @Expect(f.template("{{with .Data}}{{.}}{{else}}none{{end}}", options: TemplateOptions(data: "x")), "x")
        @Expect(f.template("{{with .Data}}{{.}}{{else}}none{{end}}", options: TemplateOptions(data: "")), "none")
        @Expect(f.template("{{with $x := .Data}}{{$x}}-{{.}}{{end}}", options: TemplateOptions(data: "v")), "v-v")
        @Expect(f.template("{{$x := 1}}{{with $x = 2}}{{$x}}{{end}}"), "2")
        @Expect(f.template("{{range SliceString \"a\" \"b\"}}{{.}}{{end}}"), "ab")
        @Expect(f.template("{{range $v := SliceString \"a\" \"b\"}}{{$v}}{{end}}"), "ab")
        @Expect(f.template("{{range $i, $v := SliceInt 4 5}}{{$i}}={{$v}};{{end}}"), "0=4;1=5;")
        @Expect(f.template("{{$i := 0}}{{$v := 0}}{{range $i, $v = SliceInt 4 5}}{{$i}}={{$v}};{{end}}"), "0=4;1=5;")
        @Expect(f.template("{{range IntRange 1 3}}{{.}}{{end}}"), "123")
        @Expect(f.template("{{range IntRange 3 1}}x{{else}}empty{{end}}"), "empty")
        let mapData = testAnyMapOf([("b", Int64(2)), ("a", Int64(1))])
        @Expect(f.template("{{range $k, $v := .Data}}{{$k}}={{$v}};{{end}}", options: TemplateOptions(data: mapData)), "a=1;b=2;")
        @Expect(f.template("{{range $v := .Data}}{{$v}};{{end}}", options: TemplateOptions(data: mapData)), "1;2;")
        @Expect(f.template("{{range .Data}}x{{else}}none{{end}}"), "none")
        @Expect(testTemplateCatch(f, "{{range 5}}x{{end}}").contains("range can't iterate"), true)
        @Expect(testTemplateCatch(f, "{{$z = 1}}").contains("undefined variable"), true)
        @Expect(f.template("{{range SliceString}}x{{else}}none{{end}}"), "none")
    }

    @TestCase
    func testTemplateBuiltins(): Unit {
        let f = Faker(9305)
        @Expect(f.template("{{eq 2 1 2 3}}|{{eq 2 1 3}}|{{ne 1 2}}|{{ne 1 1}}"), "true|false|true|false")
        @Expect(f.template("{{eq \"a\" \"a\"}}|{{eq true true}}|{{eq nil nil}}|{{eq nil 1}}"), "true|true|true|false")
        @Expect(testTemplateCatch(f, "{{eq 1 1.0}}").contains("incompatible types"), true)
        @Expect(testTemplateCatch(f, "{{eq true 1}}").contains("incompatible types"), true)
        let cmp = "{{lt 1 2}}|{{le 1 1}}|{{gt 2 1}}|{{ge 1 1}}|{{lt \"a\" \"b\"}}|{{gt \"b\" \"a\"}}|{{le \"a\" \"a\"}}|{{ge \"a\" \"a\"}}"
        @Expect(f.template(cmp), "true|true|true|true|true|true|true|true")
        @Expect(f.template("{{lt 2 1}}|{{gt 1 2}}|{{le \"b\" \"a\"}}|{{ge \"a\" \"b\"}}"), "false|false|false|false")
        @Expect(f.template("{{not 0}}|{{not 1}}|{{and 1 2 3}}|{{and 0 2}}|{{or 0 \"\" 4}}|{{or 0 \"\"}}"), "true|false|3|0|4|")
        @Expect(f.template("{{or 0 4 5}}"), "4")
        let xs: Array<String> = ["x", "y"]
        let mapData = testAnyMapOf([("a", Int64(1)), ("arr", xs)])
        let opts = TemplateOptions(data: mapData)
        @Expect(f.template("{{len \"abc\"}}|{{len (SliceInt 1 2 3)}}|{{len .Data}}", options: opts), "3|3|2")
        @Expect(f.template("{{index (SliceInt 4 5) 1}}|{{index .Data \"a\"}}|{{index .Data \"zz\"}}|{{index .Data \"arr\" 1}}", options: opts), "5|1|<no value>|y")
        @Expect(f.template("{{print 1 2 \"a\" 3}}|{{print \"a\" 1}}|{{print}}"), "1 2a3|a1|")
        @Expect(f.template("{{println 1 2 \"a\" 3}}"), "1 2 a 3\n")
        @Expect(f.template("{{printf \"%s %d %q %v %f %t %%\" \"x\" 3 \"y\" true 1.5 true}}"), "x 3 \"y\" true 1.500000 true %")
        @Expect(f.template("{{printf \"%05d\" 7}}|{{printf \"x%\"}}"), "00007|x%!(NOVERB)")
        @Expect(testTemplateCatch(f, "{{printf}}").contains("wrong number of args for printf"), true)
        @Expect(f.template("{{printf \"%s %s\" \"a\"}}"), "a %!s(MISSING)")
        @Expect(templateQuote("a\nb"), "\"a\\nb\"")
        @Expect(f.template("{{printf \"%q\" \"a\\\"b\\\\c\\td\\re\"}}"), "\"a\\\"b\\\\c\\td\\re\"")
        @Expect(f.template("{{printf \"%.1f\" 2.25}}"), "2.2")
        @Expect(testTemplateCatch(f, "{{eq 1 \"a\"}}").contains("incompatible types"), true)
        @Expect(testTemplateCatch(f, "{{lt true false}}").contains("incompatible types"), true)
        @Expect(testTemplateCatch(f, "{{len 1}}").contains("len of unsupported"), true)
        @Expect(testTemplateCatch(f, "{{index (SliceInt 1) 5}}").contains("index out of range"), true)
        @Expect(testTemplateCatch(f, "{{index 5 0}}").contains("can't index"), true)
        @Expect(testTemplateCatch(f, "{{eq 1}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{not}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{and}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{or}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{index 1}}").contains("wrong number of args"), true)
        @Expect(f.template("{{printf \"%s\" 1}}"), "%!s(int=1)")
    }

    @TestCase
    func testTemplateHelpersAndConversions(): Unit {
        let f = Faker(9306)
        let opts = TemplateOptions(funcs: testDocumentFuncs(), data: testAnyMapOf([("a", Int64(1))]))
        @Expect(f.template("{{ToUpper \"abc\"}}|{{ToLower \"ABC\"}}"), "ABC|abc")
        @Expect(f.template("{{ToInt \"42\"}}|{{ToInt \"bad\"}}|{{ToInt 3.9}}|{{ToInt true}}"), "42|0|3|0")
        @Expect(f.template("{{ToInt (index (SliceUInt 7) 0)}}|{{ToInt (index (SliceF32 7.5) 0)}}", options: opts), "7|7")
        @Expect(f.template("{{ToInt (Small \"int8\")}}|{{ToInt (Small \"int16\")}}|{{ToInt (Small \"int32\")}}|{{ToInt (Small \"int64\")}}", options: opts), "3|3|3|3")
        @Expect(f.template("{{ToInt (Small \"uint8\")}}|{{ToInt (Small \"uint16\")}}|{{ToInt (Small \"uint32\")}}|{{ToInt (Small \"uint64\")}}", options: opts), "3|3|3|3")
        @Expect(f.template("{{ToInt (Small \"float32\")}}|{{ToInt (Small \"float64\")}}", options: opts), "3|3")
        @Expect(f.template("{{ToFloat \"55.55\"}}|{{ToFloat \"bad\"}}|{{ToFloat true}}|{{ToFloat 3}}"), "55.55|0|0|3")
        @Expect(f.template("{{ToFloat (Small \"int8\")}}|{{ToFloat (Small \"int16\")}}|{{ToFloat (Small \"int32\")}}|{{ToFloat (Small \"int64\")}}", options: opts), "3|3|3|3")
        @Expect(f.template("{{ToFloat (Small \"uint8\")}}|{{ToFloat (Small \"uint16\")}}|{{ToFloat (Small \"uint32\")}}|{{ToFloat (Small \"uint64\")}}", options: opts), "3|3|3|3")
        @Expect(f.template("{{ToFloat (Small \"float32\")}}|{{ToFloat (Small \"float64\")}}", options: opts), "3.5|3.5")
        @Expect(f.template("{{ToString 3.55}}|{{ToString true}}|{{ToString false}}|{{ToString nil}}"), "3.55|true|false|")
        @Expect(f.template("{{ToString (SliceInt 1 2)}}|{{ToString (Small \"int8\")}}", options: opts), "[1,2]|3")
        @Expect(f.template("{{ToDate \"2006-1-2\"}}|{{ToDate \"bad\"}}").size, 21)
        @Expect(f.template("{{SliceAny \"hi\" 2 6.9}}"), "[hi 2 6.9]")
        @Expect(f.template("{{SliceString \"a\" \"b\"}}"), "[a b]")
        @Expect(f.template("{{SliceInt 1 2}}"), "[1 2]")
        @Expect(f.template("{{SliceUInt 1 2}}"), "[1 2]")
        @Expect(f.template("{{SliceF32 1.2 5.55}}"), "[1.2 5.55]")
        @Expect(testTemplateCatch(f, "{{ToUpper 1}}").contains("expected string"), true)
        @Expect(testTemplateCatch(f, "{{ToUpper}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{ToDate 1}}").contains("expected string"), true)
        @Expect(testTemplateCatch(f, "{{SliceString 1}}").contains("expected string"), true)
        @Expect(testTemplateCatch(f, "{{SliceInt \"x\"}}").contains("expected int"), true)
        @Expect(testTemplateCatch(f, "{{SliceUInt -1}}").contains("negative value"), true)
        @Expect(testTemplateCatch(f, "{{SliceF32 \"x\"}}").contains("expected float"), true)
        @Expect(testTemplateCatch(f, "{{IntRange 1}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{ToFloat 1 2}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{ToString}}").contains("wrong number of args"), true)
        @Expect(f.template("{{SliceAny}}"), "[]")
        @Expect(testTemplateCatchOpts(f, "{{ToUpper (Small \"int8\")}}", opts).contains("expected string"), true)
    }

    @TestCase
    func testTemplateValuesAndTruthiness(): Unit {
        let f = Faker(9307)
        let opts = TemplateOptions(funcs: testDocumentFuncs())
        @Expect(f.template("{{SliceAny 1.5 true nil}}"), "[1.5 true <no value>]")
        @Expect(f.template("{{Float64List}}", options: opts), "[1.5 2.5]")
        @Expect(f.template("{{Small \"other\"}}", options: opts), "7")
        @Expect(f.template("{{BigUInt}}", options: opts), "9223372036854775808")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: 0)), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: 1)), "yes")
        @Expect(f.template("{{if (Small \"int8\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"int16\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"int32\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"uint8\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"uint16\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"uint32\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"uint64\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"float32\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if (Small \"float64\")}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: "")), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: "x")), "yes")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Float32(0.0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Float64(0.0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: testAnyMapOf([]))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Array<Int64>())), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Int64(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Int32(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Int16(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: Int8(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: UInt64(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: UInt32(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: UInt16(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: UInt8(0))), "no")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: true)), "yes")
        @Expect(f.template("{{if .Data}}yes{{else}}no{{end}}", options: TemplateOptions(data: false)), "no")
        @Expect(f.template("{{if (Float64List)}}yes{{end}}", options: opts), "yes")
        @Expect(f.template("{{if nil}}yes{{else}}no{{end}}"), "no")
    }

    @TestCase
    func testTemplateNumbersAndComparisons(): Unit {
        let f = Faker(9308)
        let opts = TemplateOptions(funcs: testDocumentFuncs())
        @Expect(f.template("{{ge (Small \"int8\") -128}}|{{ge (Small \"int16\") -32768}}|{{ge (Small \"int32\") -1}}", options: opts), "true|true|true")
        @Expect(f.template("{{ge (Small \"uint8\") 0}}|{{ge (Small \"uint16\") 0}}|{{ge (Small \"uint32\") 0}}", options: opts), "true|true|true")
        @Expect(f.template("{{le (Small \"uint64\") 10}}|{{gt (Small \"uint64\") 1}}|{{lt (Small \"float32\") 10.0}}|{{le (Small \"float64\") 10.0}}", options: opts), "true|true|true|true")
        @Expect(f.template("{{ge 2 2}}|{{le 2 2}}|{{eq 0 0}}", options: opts), "true|true|true")
        @Expect(f.template("{{printf \"%d\" 1e2}}|{{printf \"%d\" 0x10}}|{{printf \"%d\" -0x10}}|{{printf \"%d\" -5}}"), "%!d(float64=100)|16|-16|-5")
        @Expect(f.template("{{printf \"%f\" 2}}|{{printf \"%v\" (Small \"float32\")}}", options: opts), "%!f(int=2)|3.5")
    }

    @TestCase
    func testTemplateMarkdown(): Unit {
        let f = Faker(9309)
        let doc = f.markdown()
        @Assert(doc.startsWith("\n\n\n\n\n\n\n\n\n\n\n# "))
        @Assert(doc.contains("*Author: "))
        @Assert(doc.contains("## Table of Contents\n- [Installation](#installation)\n- [Usage](#usage)\n- [License](#license)"))
        @Assert(doc.endsWith("\n"))
        @Assert(doc.split("\n").size >= 30)
        let second = Faker(9309).markdown(options: MarkdownOptions())
        @Expect(doc, second)
        var goLang = false
        var pythonLang = false
        var jsLang = false
        for (seed in 1u64..=120u64) {
            let sample = Faker(seed).markdown()
            if (sample.contains("go get ")) {
                goLang = true
            }
            if (sample.contains("pip install ")) {
                pythonLang = true
            }
            if (sample.contains("npm install ")) {
                jsLang = true
            }
        }
        @Assert(goLang && pythonLang && jsLang)
        let viaTemplate = f.template("{{Markdown nil}}")
        @Assert(viaTemplate.startsWith("\n\n\n\n\n\n\n\n\n\n\n# "))
        let noArgs = f.template("{{Markdown}}")
        @Assert(noArgs.contains("*Author: "))
    }

    @TestCase
    func testTemplateLookupAndMetadata(): Unit {
        let f = Faker(9310)
        let info = testInfoOf(getFuncLookup("template"))
        @Expect(info.category, "template")
        @Expect(info.output, "string")
        @Expect(info.contentType, "text/plain")
        @Expect(info.params.size, 2)
        @Expect(info.params[0].field, "template")
        @Expect(info.params[1].field, "data")
        let params = testOptionalTokenParams("template", "{{range IntRange 1 (ToInt .Data)}}{{FirstName}} {{LastName}}\\n{{end}}")
        params.add("data", "5")
        let rendered = testAnyAsString(callLookupGenerate(f, info, params))
        @Expect(rendered.split("\n").size - 1, 5)
        let noData = testOptionalTokenParams("template", "{{.Data}}")
        @Expect(testAnyAsString(callLookupGenerate(f, info, noData)), "<no value>")
        let dataParams = testOptionalTokenParams("template", "{{.Data}}")
        dataParams.add("data", "plain")
        @Expect(testAnyAsString(callLookupGenerate(f, info, dataParams)), "plain")
        @Expect(testTemplateCatch(f, "").contains("empty"), true)
        @Expect(testTemplateCatchOpts(f, "{{", TemplateOptions()).contains("unclosed action"), true)
        var thrown = 0
        try {
            callLookupGenerate(f, info, newMapParams())
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: template")
        }
        try {
            callLookupGenerate(f, info, testOptionalTokenParams("template", "{{"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Assert(e.message.contains("unclosed action"))
        }
        @Expect(thrown, 2)
        let mdInfo = testInfoOf(getFuncLookup("markdown"))
        @Expect(mdInfo.category, "template")
        @Expect(mdInfo.output, "string")
        @Expect(mdInfo.params.size, 0)
        let md = testAnyAsString(callLookupGenerate(f, mdInfo, newMapParams()))
        @Assert(md.contains("*Author: "))
    }

    @TestCase
    func testTemplateGetAny(): Unit {
        let f = Faker(9313)
        let info = Info(params: [Param(field: "v", paramType: "string")])
        @Expect(testAnyAsInt(info.getAny(testOptionalTokenParams("v", "42"), "v")), 42)
        @Expect(testAnyAsInt(info.getAny(testOptionalTokenParams("v", "-7"), "v")), -7)
        @Expect(testAnyAsFloat(info.getAny(testOptionalTokenParams("v", "3.5"), "v")), 3.5)
        @Expect(testAnyAsBool(info.getAny(testOptionalTokenParams("v", "true"), "v")), true)
        @Expect(testAnyAsBool(info.getAny(testOptionalTokenParams("v", "TRUE"), "v")), true)
        @Expect(testAnyAsBool(info.getAny(testOptionalTokenParams("v", "false"), "v")), false)
        @Expect(testAnyAsBool(info.getAny(testOptionalTokenParams("v", "F"), "v")), false)
        @Expect(testAnyAsBool("x"), false)
        @Expect(testAnyAsString(info.getAny(testOptionalTokenParams("v", "plain"), "v")), "plain")
        @Expect(testAnyAsString(info.getAny(testOptionalTokenParams("v", "\"hello\""), "v")), "hello")
        let arr = testAnyAsAnyArray(info.getAny(testOptionalTokenParams("v", "[1,true,\"x\",null]"), "v"))
        @Expect(arr.size, 4)
        @Expect(testAnyAsFloat(arr[0]), 1.0)
        @Expect(testAnyAsBool(arr[1]), true)
        @Expect(testAnyAsString(arr[2]), "x")
        @Expect(testIsUnit(arr[3]), true)
        let map = testAnyAsMap(info.getAny(testOptionalTokenParams("v", "{\"a\":2}"), "v"))
        @Expect(testAnyAsFloat(templateField(map, "a")), 2.0)
        @Expect(testIsUnit(templateField(HashMap<String, Any>(), "a")), true)
        @Expect(testIsUnit(info.getAny(testOptionalTokenParams("v", "null"), "v")), true)
        var thrown = 0
        try {
            let _ = info.getAny(newMapParams(), "v")
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 1)
        @Expect(testIsUnit(jsonNodeToAny(JsonNull)), true)
        @Expect(testAnyAsBool(jsonNodeToAny(JsonBool(true))), true)
        @Expect(testAnyAsString(jsonNodeToAny(JsonString("s"))), "s")
        @Expect(testAnyAsFloat(jsonNodeToAny(JsonNumber("1.5"))), 1.5)
        @Expect(testAnyAsInt("x"), -1)
        @Expect(testAnyAsFloat("x"), -1.0)
        @Expect(testAnyAsAnyArray("x").size, 0)
        @Expect(testIsUnit("x"), false)
        @Expect(testTemplateCatch(f, "ok"), "")
        @Expect(testTemplateCatchOpts(f, "ok", TemplateOptions()), "")
        let listInfo = Info(params: [Param(field: "v", paramType: "[string]", defaultValue: "[]")])
        @Expect(testTemplateCallCatch({=> let _ = listInfo.getAny(newMapParams(), "v")}).contains("could not find field"), true)
    }

    @TestCase
    func testTemplateParamWrappers(): Unit {
        let f = Faker(9311)
        @Expect(f.template("{{Capitalize \"abc\"}}"), "Abc")
        @Expect(f.template("{{Generate \"x\"}}"), "x")
        @Expect(f.template("{{Bothify \"###\"}}").size, 3)
        @Expect(f.template("{{Lexify \"??\"}}").size, 2)
        @Expect(f.template("{{Numerify \"##\"}}").size, 2)
        @Expect(f.template("{{Regex \"[a-c]\"}}").size, 1)
        @Expect(f.template("{{ShuffleString \"abc\"}}").size, 3)
        @Expect(f.template("{{LetterCase true}}").size, 1)
        @Expect(f.template("{{LetterN 3}}").size, 3)
        @Expect(f.template("{{DigitN 2}}").size, 2)
        @Assert(f.template("{{LogLevel \"apache\"}}").size > 0)
        @Expect(f.template("{{RandomString (SliceString \"only\")}}"), "only")
        @Expect(f.template("{{RandomString 3}}").size, 3)
        @Expect(f.template("{{RandomStringFrom (SliceString \"a\") 4}}"), "aaaa")
        @Assert(f.template("{{URLSlug}}").size > 0)
        @Assert(f.template("{{URLSlug 2}}").size > 0)
        @Expect(f.template("{{DateRange (ToDate \"2006-01-02\") (ToDate \"2006-01-02\")}}"), "2006-01-02")
        let price = templateToFloat(f.template("{{Price 1.0 2.0}}"))
        @Assert(price >= 1.0 && price <= 2.0)
        let num = templateToInt(f.template("{{Number 1 2}}"))
        @Assert(num == 1 || num == 2)
        let numOrMin = templateToInt(f.template("{{NumberOrMin 1 2}}"))
        @Assert(numOrMin == 1 || numOrMin == 2)
        let intN = templateToInt(f.template("{{IntN 5}}"))
        @Assert(intN >= 0 && intN < 5)
        let intBelow = templateToInt(f.template("{{Int64Below 5}}"))
        @Assert(intBelow >= 0 && intBelow < 5)
        let uintN = templateToInt(f.template("{{UintN 5}}"))
        @Assert(uintN >= 0 && uintN < 5)
        let uintRange = templateToInt(f.template("{{UintRange 1 5}}"))
        @Assert(uintRange >= 1 && uintRange <= 5)
        let f32 = templateToFloat(f.template("{{Float32Range 1.0 2.0}}"))
        @Assert(f32 >= 1.0 && f32 <= 2.0)
        let f64 = templateToFloat(f.template("{{Float64Range 1.0 2.0}}"))
        @Assert(f64 >= 1.0 && f64 <= 2.0)
        let below = templateToFloat(f.template("{{Float64Below 5.0}}"))
        @Assert(below >= 0.0 && below < 5.0)
        @Assert(f.template("{{HexUint 8}}").size > 0)
        @Assert(f.template("{{Dice 3 (SliceInt 6)}}").startsWith("["))
        @Assert(f.template("{{Dice 2 (SliceUInt 6)}}").startsWith("["))
        let rint = templateToInt(f.template("{{RandomInt (SliceInt 1 2)}}"))
        @Assert(rint == 1 || rint == 2)
        let ruint = templateToInt(f.template("{{RandomUint (SliceUInt 1 2)}}"))
        @Assert(ruint == 1 || ruint == 2)
        @Assert(f.template("{{Teams (SliceString \"a\") (SliceString \"t\")}}").size > 0)
        @Expect(f.template("{{Weighted (SliceAny \"only\") (SliceF32 1)}}"), "only")
        @Expect(f.template("{{Password true true true true true 20}}").size, 20)
        @Expect(f.template("{{Password false false false false false 5}}").size, 5)
        @Assert(f.template("{{Paragraph}}").size > 0)
        @Assert(f.template("{{Paragraph 1}}").size > 0)
        @Assert(f.template("{{Paragraph 1 1}}").size > 0)
        @Assert(f.template("{{Paragraph 1 1 2}}").size > 0)
        @Assert(f.template("{{Sentence}}").size > 0)
        @Assert(f.template("{{Sentence 3}}").size > 0)
        @Assert(f.template("{{LoremIpsumSentence 3}}").size > 0)
        @Assert(f.template("{{LoremIpsumParagraph 2 2 3 `\\n`}}").contains("\n"))
        let lat = templateToFloat(f.template("{{LatitudeInRange 21 42}}"))
        @Assert(lat >= 21.0 && lat <= 42.0)
        let lon = templateToFloat(f.template("{{LongitudeInRange 21 42}}"))
        @Assert(lon >= 21.0 && lon <= 42.0)
        @Expect(f.template("{{ImageUrl}}").contains("/640/480"), true)
        @Expect(f.template("{{ImageUrl 100}}").contains("/100/480"), true)
        @Expect(f.template("{{ImageUrl 100 200}}").contains("/100/200"), true)
        @Assert(f.template("{{CSV nil}}").size > 0)
        @Assert(f.template("{{JSON}}").size > 0)
        @Assert(f.template("{{XML nil}}").size > 0)
        @Assert(f.template("{{FixedWidth}}").size > 0)
        @Assert(f.template("{{Svg nil}}").size > 0)
        @Assert(f.template("{{ProductISBN nil}}").size > 0)
        @Assert(f.template("{{Markdown nil}}").size > 0)
        @Assert(f.template("{{CreditCardNumber nil}}").size >= 13)
        @Assert(f.template("{{CreditCardNumber}}").size >= 13)
        @Expect(testTemplateCatch(f, "{{URLSlug 1 2}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{Paragraph 1 1 1 1}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{Sentence 1 2}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{ImageUrl 1 2 3}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{FixedWidth \"x\"}}").contains("want nil or no args"), true)
        @Expect(testTemplateCatch(f, "{{CreditCardNumber nil nil}}").contains("want nil or no args"), true)
        @Expect(testTemplateCatch(f, "{{FirstName 1}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{NoSuchFunction}}").contains("not defined"), true)
        @Expect(testTemplateCatch(f, "{{LetterCase \"x\"}}").contains("expected bool"), true)
        @Expect(testTemplateCatch(f, "{{Dice 1 2}}").contains("expected array"), true)
        @Expect(testTemplateCatch(f, "{{LetterN \"x\"}}").contains("expected int"), true)
        @Expect(testTemplateCatch(f, "{{UintN \"x\"}}").contains("expected uint"), true)
        @Expect(testTemplateCatch(f, "{{Price \"x\" 1.0}}").contains("expected float"), true)
        @Expect(testTemplateCatch(f, "{{RandomStringFrom (SliceInt 1) 2}}").contains("expected string"), true)
        @Expect(testTemplateCatch(f, "{{RandomUint (SliceString \"a\")}}").contains("expected uint"), true)
    }

    @TestCase
    func testTemplateHelperInternals(): Unit {
        @Expect(templateRequireInt(Int32(3), "t"), 3)
        @Expect(templateRequireInt(Int16(3), "t"), 3)
        @Expect(templateRequireInt(Int8(3), "t"), 3)
        @Expect(templateRequireInt(UInt64(3), "t"), 3)
        @Expect(templateRequireInt(UInt32(3), "t"), 3)
        @Expect(templateRequireInt(UInt16(3), "t"), 3)
        @Expect(templateRequireInt(UInt8(3), "t"), 3)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireInt(UInt64(Int64.Max) + 1u64, "t")}).contains("overflow"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireInt("x", "t")}).contains("expected int"), true)
        @Expect(templateRequireUInt(UInt64(3), "t"), 3u64)
        @Expect(templateRequireUInt(UInt32(3), "t"), 3u64)
        @Expect(templateRequireUInt(UInt16(3), "t"), 3u64)
        @Expect(templateRequireUInt(UInt8(3), "t"), 3u64)
        @Expect(templateRequireUInt(Int64(3), "t"), 3u64)
        @Expect(templateRequireUInt(Int32(3), "t"), 3u64)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireUInt(Int64(-1), "t")}).contains("negative value"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireUInt(Int32(-1), "t")}).contains("negative value"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireUInt("x", "t")}).contains("expected uint"), true)
        @Expect(templateRequireFloat(Float64(3.5), "t"), 3.5)
        @Expect(templateRequireFloat(Float32(3.5), "t"), 3.5)
        @Expect(templateRequireFloat(Int64(3), "t"), 3.0)
        @Expect(templateRequireFloat(Int32(3), "t"), 3.0)
        @Expect(templateRequireFloat(Int16(3), "t"), 3.0)
        @Expect(templateRequireFloat(Int8(3), "t"), 3.0)
        @Expect(templateRequireFloat(UInt64(3), "t"), 3.0)
        @Expect(templateRequireFloat(UInt32(3), "t"), 3.0)
        @Expect(templateRequireFloat(UInt16(3), "t"), 3.0)
        @Expect(templateRequireFloat(UInt8(3), "t"), 3.0)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireFloat("x", "t")}).contains("expected float"), true)
        @Expect(templateRequireBool(true, "t"), true)
        @Expect(templateRequireBool(false, "t"), false)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireBool("x", "t")}).contains("expected bool"), true)
        let arr: Array<String> = ["a", "b"]
        @Expect(templateRequireArray(arr, "t").size, 2)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireArray(5, "t")}).contains("expected array"), true)
        @Expect(templateRequireStringArray(arr, "t")[1], "b")
        let ints: Array<Int64> = [1, 2]
        @Expect(templateRequireIntArray(ints, "t")[1], 2)
        let uints: Array<UInt64> = [1u64, 2u64]
        @Expect(templateRequireUIntArray(uints, "t")[1], 2u64)
        let floats: Array<Float64> = [1.5, 2.5]
        @Expect(templateRequireFloatArray(floats, "t")[0], 1.5)
        @Expect(testTemplateCallCatch({=> let _ = templateField("x", "y")}).contains("can't evaluate field"), true)
        let scope = TemplateScope(parent: None)
        @Expect(testTemplateCallCatch({=> let _ = templateLookupVar(scope, "$nope")}).contains("undefined variable"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateRequireInt(1, "t")}), "")
        let fmtDash: Array<Any> = ["%-"]
        let fmtFive: Array<Any> = ["%5"]
        @Expect(templateFormatPrintf(fmtDash), "%!(NOVERB)")
        @Expect(templateFormatPrintf(fmtFive), "%!(NOVERB)")
    }

    @TestCase
    func testTemplateParserAndEngineEdges(): Unit {
        let f = Faker(9312)
        @Expect(f.template("a{{}}b"), "ab")
        @Expect(f.template("{{ \"\\x6a\\x4A\\u00e9\\u00E9\" }}"), "jJ\u{e9}\u{e9}")
        @Expect(f.template("{{ \"a\\nb\" }}"), "a\nb")
        @Expect(f.template("{{\"a\" -}}  {{\"b\"}}"), "ab")
        @Expect(f.template("{{\"a\"}}{{- \"b\"}}"), "ab")
        @Expect(f.template("{{print FirstName}}").size > 0, true)
        @Expect(f.template("{{printf \"%d\" 1e+2}}"), "%!d(float64=100)")
        @Expect(f.template("{{print (print (1))}}"), "1")
        let toks = templateTokenize("0x1fg")
        @Expect(toks.size, 2)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("\"\\x")}).contains("invalid string escape"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("\"\\x4\"")}).contains("invalid string escape"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("\"\\q\"")}).contains("invalid string escape"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("\"a\\")}).contains("unterminated quoted string"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("\"abc")}).contains("unterminated quoted string"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("0x")}).contains("invalid number"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateScanNumber("-".toRuneArray(), 0)}).contains("invalid number"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateTokenize("`abc")}).contains("unterminated raw string"), true)
        @Expect(testTemplateCatch(f, "{{a:b}}").contains("unexpected character ':'"), true)
        @Expect(testTemplateCatch(f, "{{#}}").contains("unexpected character"), true)
        @Expect(testTemplateCatch(f, "{{`abc}}").contains("unterminated raw string"), true)
        @Expect(testTemplateCatch(f, "{{/* abc }}").contains("unclosed comment"), true)
        @Expect(testTemplateCatch(f, "{{1e+}}").contains("invalid number"), true)
        @Expect(testTemplateCatch(f, "{{123abc}}").contains("invalid number"), true)
        @Expect(testTemplateCatch(f, "{{(1}}").contains("unclosed left paren"), true)
        @Expect(testTemplateCatch(f, "{{1 )}}").contains("unexpected token"), true)
        @Expect(testTemplateCatch(f, "{{1 |}}").contains("missing value for command"), true)
        @Expect(testTemplateCatch(f, "{{1 2}}").contains("can't give argument"), true)
        @Expect(testTemplateCallCatch({=> let _ = TemplateExprParser(Array<TemplateToken>(), 0, 0).parseOperand()}).contains("missing operand"), true)
        @Expect(testTemplateCatch(f, "{{999999999999999999999999999999}}").contains("invalid integer"), true)
        let badFloatTokens = [TemplateToken(kind: TK_FLOAT, text: "bad")]
        let badFloatParser = TemplateExprParser(badFloatTokens, 0, 1)
        @Expect(testTemplateCallCatch({=> let _ = badFloatParser.parsePipeline()}).contains("invalid float"), true)
        @Expect(testTemplateCatch(f, "{{)}}").contains("unexpected token"), true)
        @Expect(testTemplateCatch(f, "{{$x :=}}").contains("missing pipeline"), true)
        @Expect(testTemplateCatch(f, "{{if true}}x").contains("missing end"), true)
        @Expect(testTemplateCatch(f, "{{end}}").contains("unexpected end"), true)
        @Expect(testTemplateCatch(f, "{{else}}").contains("unexpected else"), true)
        @Expect(testTemplateCatch(f, "{{define}}x{{end}}").contains("missing value for define clause"), true)
        @Expect(testTemplateCatch(f, "{{define .Data}}x{{end}}").contains("unexpected \".Data\" in define clause"), true)
        @Expect(testTemplateCatch(f, "{{define 1}}x{{end}}").contains("unexpected \"1\" in define clause"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\" 1}}x{{end}}").contains("unexpected \"1\" in define clause"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\"}}x").contains("missing end"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\"}}x{{end y}}").contains("unexpected tokens after end"), true)
        @Expect(testTemplateCatch(f, "{{block}}x{{end}}").contains("missing value for block clause"), true)
        @Expect(testTemplateCatch(f, "{{block .Data \"p\"}}x{{end}}").contains("unexpected \".Data\" in block clause"), true)
        @Expect(testTemplateCatch(f, "{{block \"x\"}}x{{end}}").contains("missing value for block clause"), true)
        @Expect(testTemplateCatch(f, "{{block \"x\" \"p\"}}x").contains("missing end"), true)
        @Expect(testTemplateCatch(f, "{{block \"x\" \"p\"}}x{{end y}}").contains("unexpected tokens after end"), true)
        @Expect(testTemplateCatch(f, "{{template}}").contains("missing value for template clause"), true)
        @Expect(testTemplateCatch(f, "{{template .Data}}").contains("unexpected \".Data\" in template clause"), true)
        @Expect(testTemplateCatch(f, "{{template \"x\" | printf \"%q\"}}").contains("unexpected \"|\" in template clause"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\"}}{{end}}").isEmpty(), true)
        @Expect(testTemplateCatch(f, "{{if true}}a{{else x}}b{{end}}").contains("unexpected tokens after else"), true)
        @Expect(testTemplateCatch(f, "{{if true}}a{{end x}}").contains("unexpected tokens after end"), true)
        @Expect(testTemplateCatch(f, "{{with 1}}a{{else x}}b{{end}}").contains("unexpected tokens after else"), true)
        @Expect(testTemplateCatch(f, "{{with 1}}a{{end x}}").contains("unexpected tokens after end"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt 1 2}}a{{else x}}b{{end}}").contains("unexpected tokens after else"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt 1 2}}a{{end x}}").contains("unexpected tokens after end"), true)
        @Expect(testTemplateCatch(f, "{{\"x\" | .}}").contains("can't give argument to non-function"), true)
        @Expect(testTemplateCatch(f, "{{$unknown}}").contains("undefined variable"), true)
        let chunks = ArrayList<TemplateChunk>()
        chunks.add(TemplateUnknownChunk())
        let parser = TemplateParser(chunks: chunks)
        @Expect(testTemplateCallCatch({=> let _ = parser.parseAll()}).contains("unknown chunk"), true)
        let state = TemplateEvalState(faker: f, root: (), funcs: HashMap<String, TemplateFunc>())
        let scope = TemplateScope(parent: None)
        scope.define("$", ())
        @Expect(testTemplateCallCatch({=> let _ = templateEvalExpr(TemplateUnknownExpr(), (), scope, state)}).contains("unknown expression"), true)
        let stmts = ArrayList<TemplateStmt>()
        stmts.add(TemplateUnknownStmt())
        let sb = StringBuilder()
        @Expect(testTemplateCallCatch({=> let _ = templateEvalStatements(stmts, (), scope, state, sb)}).contains("unknown statement"), true)
        @Expect(testTemplateCallCatch({=> let _ = templateEvalCommand(TemplateCommand(), (), scope, state, None)}).contains("missing command"), true)
        @Expect(testIsUnit(templateEvalPipeline(TemplatePipeline(commands: Array<TemplateCommand>()), (), scope, state)), true)
        let call = TemplateCallExpr(name: "SliceInt", args: [TemplateLiteralExpr(value: Int64(1)), TemplateLiteralExpr(value: Int64(2))])
        let callValue = templateEvalExpr(call, (), scope, state)
        @Expect(templateToInt(templateIndexValue(callValue, Int64(1))), 2)
    }

    @TestCase
    func testTemplateDefinitionsAndBlocks(): Unit {
        let f = Faker(9320)
        @Expect(f.template("{{define \"x\"}}X{{.}}{{end}}A{{template \"x\" \"d\"}}B"), "AXdB")
        @Expect(f.template("A{{template \"x\" \"d\"}}B{{define \"x\"}}X{{.}}{{end}}"), "AXdB")
        @Expect(f.template("{{define \"x\"}}X{{.}}{{end}}[{{template \"x\"}}]"), "[X<no value>]")
        @Expect(f.template("A{{block \"b\" \"p\"}}B{{.}}{{end}}C"), "ABpC")
        @Expect(f.template("{{define \"a\"}}{{block \"b\" \"q\"}}B{{.}}{{end}}{{end}}{{template \"a\"}}"), "Bq")
        @Expect(f.template("{{if true}}{{block \"x\" \"p\"}}B{{end}}{{end}}"), "B")
        @Expect(f.template("{{- define \"x\" -}} X {{- end -}} A {{- template \"x\" -}} B "), "AXB ")
        @Expect(f.template("{{define \"x\"}}[{{.}}]{{end}}{{template \"x\" (print \"a\" \"b\")}}"), "[ab]")
        @Expect(f.template("{{define \"x\"}}[{{$}}|{{.}}]{{end}}{{template \"x\" \"arg\"}}"), "[arg|arg]")
        @Expect(f.template("{{define \"leaf\"}}L{{end}}{{define \"mid\"}}{{template \"leaf\"}}{{end}}{{template \"mid\"}}"), "L")
        @Expect(f.template("{{define \"x\"}}[{{.Data}}]{{end}}{{template \"x\" .}}", options: TemplateOptions(data: "d")), "[d]")
        @Expect(testTemplateCatch(f, "{{define \"x\"}}a{{end}}{{define \"x\"}}b{{end}}{{template \"x\"}}").contains("multiple definition of template \"x\""), true)
        @Expect(testTemplateCatch(f, "{{define \"CodeRun\"}}X{{end}}A{{template \"CodeRun\"}}").contains("multiple definition of template \"CodeRun\""), true)
        @Expect(testTemplateCatch(f, "{{if true}}{{define \"x\"}}X{{end}}{{template \"x\"}}{{end}}").contains("unexpected <define>"), true)
        @Expect(testTemplateCatch(f, "{{template \"nope\"}}").contains("not defined"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\"}}[{{.}}]{{end}}{{template \"x\" \"a\" \"b\"}}").contains("can't give argument"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\"}}{{$v}}{{end}}{{$v := \"caller\"}}{{template \"x\"}}").contains("undefined variable"), true)
        let templates = HashMap<String, ArrayList<TemplateStmt>>()
        templates.add("x", ArrayList<TemplateStmt>())
        let state = TemplateEvalState(faker: f, root: (), funcs: HashMap<String, TemplateFunc>(), templates: templates)
        state.depth = TEMPLATE_MAX_DEPTH
        let sb = StringBuilder()
        @Expect(testTemplateCallCatch({=> templateExecuteNamed(state, "x", (), sb)}).contains("exceeded maximum template depth"), true)
    }

    @TestCase
    func testTemplateBreakAndContinue(): Unit {
        let f = Faker(9323)
        @Expect(f.template("{{range SliceInt 1 2 3 4 5}}{{if eq . 3}}{{break}}{{end}}{{.}}{{end}}"), "12")
        @Expect(f.template("{{range SliceInt 1 2 3 4 5}}{{if eq . 3}}{{continue}}{{end}}{{.}}{{end}}"), "1245")
        @Expect(f.template("{{range SliceInt 1 2 3}}{{range SliceInt 10 20 30}}{{if eq . 20}}{{break}}{{end}}{{.}}{{end}};{{end}}"), "10;10;10;")
        @Expect(f.template("{{range SliceInt 1 2 3}}{{range SliceInt 10 20 30}}{{if eq . 20}}{{continue}}{{end}}{{.}}{{end}};{{end}}"), "1030;1030;1030;")
        @Expect(f.template("{{range SliceInt 1 2 3}}{{with .}}{{if eq . 2}}{{break}}{{end}}{{.}}{{end}}{{end}}"), "1")
        @Expect(f.template("{{range SliceInt 1 2}}{{with 0}}x{{else}}{{break}}{{end}}Y{{end}}"), "")
        @Expect(f.template("{{range SliceInt 1 2 3}}{{with 0}}x{{else}}{{if eq . 2}}{{continue}}{{end}}{{end}}{{.}}{{end}}"), "13")
        @Expect(f.template("{{range SliceInt 1 2 3}}{{range SliceInt}}{{else}}{{break}}{{end}}X{{end}}"), "XXX")
        @Expect(f.template("{{range SliceInt 1 2 3}}{{range SliceInt}}{{else}}{{continue}}{{end}}X{{end}}"), "")
        @Expect(f.template("{{range SliceInt 1 2}}A{{range SliceInt}}{{else}}{{if true}}{{break}}{{end}}{{end}}B{{end}}"), "ABAB")
        @Expect(f.template("{{range $i, $v := SliceInt 1 2 3}}{{if eq $i 1}}{{break}}{{end}}{{$v}}{{end}}"), "1")
        @Expect(f.template("{{define \"x\"}}{{range SliceInt 1 2 3}}{{if eq . 2}}{{break}}{{end}}{{.}}{{end}}{{end}}{{template \"x\"}}"), "1")
        @Expect(f.template("{{define \"y\"}}{{range SliceInt 1 2 3}}{{if eq . 2}}{{continue}}{{end}}{{.}}{{end}}{{end}}{{template \"y\"}}"), "13")
        @Expect(f.template("{{range SliceInt 1 2}}{{block \"b\" .}}{{range SliceInt 3 4}}{{break}}{{end}}x{{end}}{{break}}{{end}}"), "x")
        @Expect(testTemplateCatch(f, "{{break}}").contains("{{break}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{continue}}").contains("{{continue}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{if true}}{{break}}{{end}}").contains("{{break}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{define \"x\"}}{{break}}{{end}}").contains("{{break}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt}}{{else}}{{break}}{{end}}").contains("{{break}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt}}{{else}}{{continue}}{{end}}").contains("{{continue}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt 1 2}}{{block \"b\" .}}{{break}}{{end}}{{end}}").contains("{{break}} outside {{range}}"), true)
        @Expect(testTemplateCatch(f, "{{break 1}}").contains("unexpected \"1\" in {{break}}"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt 1 2}}{{continue 1}}{{end}}").contains("unexpected \"1\" in {{continue}}"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt 1 2}}{{break | printf}}{{end}}").contains("unexpected \"|\" in {{break}}"), true)
        @Expect(testTemplateCatch(f, "{{range SliceInt 1 2}}{{break .Data}}{{end}}").contains("unexpected \".Data\" in {{break}}"), true)
    }

    @TestCase
    func testTemplatePrintfFormatting(): Unit {
        let f = Faker(9324)
        let emptyArgs: Array<Any> = []
        @Expect(testTemplateCallCatch({=> let _ = templateFormatPrintf(emptyArgs)}).contains("wrong number of args for printf"), true)
        @Expect(testTemplateCatch(f, "{{printf 1}}").contains("expected string"), true)
        @Expect(f.template("{{ToString \"abc\"}}"), "abc")
        @Expect(testPrintf("%05d", [Int64(7)]), "00007")
        @Expect(testPrintf("%+d", [Int64(7)]), "+7")
        @Expect(testPrintf("% d", [Int64(7)]), " 7")
        @Expect(testPrintf("% d", [Int64(-7)]), "-7")
        @Expect(testPrintf("%+d", [Int64(-7)]), "-7")
        @Expect(testPrintf("%+d", [Int64(0)]), "+0")
        @Expect(testPrintf("%05d|", [Int64(-7)]), "-0007|")
        @Expect(testPrintf("%-5d|", [Int64(7)]), "7    |")
        @Expect(testPrintf("%1d", [Int64(7)]), "7")
        @Expect(testPrintf("%5d", [Int64(7)]), "    7")
        @Expect(testPrintf("%.3d", [Int64(7)]), "007")
        @Expect(testPrintf("%5.3d", [Int64(7)]), "  007")
        @Expect(testPrintf("%05.3d", [Int64(7)]), "  007")
        @Expect(testPrintf("%-5.3d|", [Int64(7)]), "007  |")
        @Expect(testPrintf("%+.3d", [Int64(7)]), "+007")
        @Expect(testPrintf("%.0d", [Int64(7)]), "7")
        @Expect(testPrintf("%.0d", [Int64(0)]), "")
        @Expect(testPrintf("%5.0d", [Int64(0)]), "     ")
        @Expect(testPrintf("%-5.0d|", [Int64(0)]), "     |")
        @Expect(testPrintf("%05.0d", [Int64(0)]), "     ")
        @Expect(testPrintf("%*.*d", [Int64(0), Int64(0), Int64(0)]), "")
        @Expect(testPrintf("% d", [Float64(2.5)]), "%!d(float64=2.5)")
        @Expect(testPrintf("%+v", [Int64(7)]), "7")
        @Expect(testPrintf("% v", [Int64(7)]), " 7")
        @Expect(testPrintf("%5v", [Int64(7)]), "    7")
        @Expect(testPrintf("%05v", [Int64(7)]), "00007")
        @Expect(testPrintf("%#d", [Int64(7)]), "7")
        @Expect(testPrintf("%#b", [Int64(5)]), "0b101")
        @Expect(testPrintf("%#o", [Int64(8)]), "010")
        @Expect(testPrintf("%#.4o", [Int64(8)]), "0010")
        @Expect(testPrintf("%#O", [Int64(8)]), "0o010")
        @Expect(testPrintf("%O", [Int64(8)]), "0o10")
        @Expect(testPrintf("%#x", [Int64(-255)]), "-0xff")
        @Expect(testPrintf("%#X", [Int64(255)]), "0XFF")
        @Expect(testPrintf("%x", [Int64(-255)]), "-ff")
        @Expect(testPrintf("%.4x", [Int64(-255)]), "-00ff")
        @Expect(testPrintf("%# .4x", [Int64(255)]), " 0x00ff")
        @Expect(testPrintf("%#.0x", [Int64(0)]), "")
        @Expect(testPrintf("%.0o", [Int64(0)]), "")
        @Expect(testPrintf("%#.0o", [Int64(0)]), "")
        @Expect(testPrintf("%#.0b", [Int64(0)]), "")
        @Expect(testPrintf("%#v", [UInt64(255)]), "0xff")
        @Expect(testPrintf("%#v", [Int64(7)]), "7")
        @Expect(testPrintf("%+v", [UInt64(255)]), "255")
        @Expect(testPrintf("%d", [UInt64.Max]), "18446744073709551615")
        @Expect(testPrintf("%x", [UInt64.Max]), "ffffffffffffffff")
        @Expect(testPrintf("%d", [Int64.Min]), "-9223372036854775808")
        @Expect(testPrintf("%s", [Int64(1)]), "%!s(int=1)")
        @Expect(testPrintf("%z", [Int64(1)]), "%!z(int=1)")
        @Expect(testPrintf("%d", [Float64(1.5)]), "%!d(float64=1.5)")
        @Expect(testPrintf("%f", [Int64(2)]), "%!f(int=2)")
        @Expect(testPrintf("%s", [Float64(1.0)]), "%!s(float64=1)")
        @Expect(testPrintf("%s", [Float32(1.5)]), "%!s(float32=1.5)")
        @Expect(testPrintf("%q", ["a\"b\\c\td\re"]), "\"a\\\"b\\\\c\\td\\re\"")
        @Expect(testPrintf("%q", ["é\u{0085}\u{0001}"]), "\"é\\u0085\\x01\"")
        @Expect(testPrintf("%q", ["\u{0007}\u{0008}\u{000C}\u{000B}\u{001B}"]), "\"\\a\\b\\f\\v\\x1b\"")
        @Expect(testPrintf("%q", ["\u{E0001}"]), "\"\\U000e0001\"")
        @Expect(testPrintf("%q", ["é\u{3002}😀"]), "\"é\u{3002}😀\"")
        @Expect(testPrintf("%q", [Int64(65)]), "'A'")
        @Expect(testPrintf("%q", [Int64(10)]), "'\\n'")
        @Expect(testPrintf("%q", [Int64(128512)]), "'😀'")
        @Expect(testPrintf("%q", [Int64(-1)]), "'�'")
        @Expect(testPrintf("%q", [Int64(0xD800)]), "'�'")
        @Expect(testPrintf("%q", [Int64(0x7F)]), "'\\x7f'")
        @Expect(testPrintf("%q", [Int64(0x80)]), "'\\u0080'")
        @Expect(testPrintf("%q", [Int64(39)]), "'\\''")
        @Expect(testPrintf("%q", [Int64(92)]), "'\\\\'")
        @Expect(testPrintf("%+q", ["abc"]), "\"abc\"")
        @Expect(testPrintf("%+q", ["é\u{0085}"]), "\"\\u00e9\\u0085\"")
        @Expect(testPrintf("%#q", ["abc"]), "`abc`")
        @Expect(testPrintf("%#q", ["a\tb"]), "`a\tb`")
        @Expect(testPrintf("%#q", ["a`b"]), "\"a`b\"")
        @Expect(testPrintf("%#q", ["a\nb"]), "\"a\\nb\"")
        @Expect(testPrintf("%#q", ["\u{FEFF}x"]), "\"\\ufeffx\"")
        @Expect(testPrintf("%#q", ["a\u{007F}b"]), "\"a\\x7fb\"")
        @Expect(testPrintf("%.2s", ["héllo"]), "hé")
        @Expect(testPrintf("%5s|", ["é"]), "    é|")
        @Expect(testPrintf("%-5s|", ["é"]), "é    |")
        @Expect(testPrintf("%.0s", ["abc"]), "")
        @Expect(testPrintf("%.0q", ["abc"]), "\"\"")
        @Expect(testPrintf("%5q|", ["a"]), "  \"a\"|")
        @Expect(testPrintf("%.2q", ["héllo"]), "\"hé\"")
        @Expect(testPrintf("%s", ["hi"]), "hi")
        @Expect(testPrintf("%2s", ["hello"]), "hello")
        @Expect(testPrintf("%*s", [Int64(0), "hi"]), "hi")
        @Expect(testPrintf("%05s", ["hi"]), "000hi")
        @Expect(testPrintf("%05q", ["a"]), "00\"a\"")
        @Expect(testPrintf("%5v", ["hi"]), "   hi")
        @Expect(testPrintf("%05v", ["hi"]), "000hi")
        @Expect(testPrintf("%v", ["hi"]), "hi")
        @Expect(testPrintf("%#v", ["hi"]), "\"hi\"")
        @Expect(testPrintf("%d", ["x"]), "%!d(string=x)")
        @Expect(testPrintf("%x", ["hi"]), "6869")
        @Expect(testPrintf("%X", ["hi"]), "6869")
        @Expect(testPrintf("%x", ["é"]), "c3a9")
        @Expect(testPrintf("%X", ["é"]), "C3A9")
        @Expect(testPrintf("% x", ["hi"]), "68 69")
        @Expect(testPrintf("%# x", ["hi"]), "0x68 0x69")
        @Expect(testPrintf("%#X", ["hi"]), "0X6869")
        @Expect(testPrintf("%.1x", ["é"]), "c3")
        @Expect(testPrintf("%5x", ["hi"]), " 6869")
        @Expect(testPrintf("%-5x", ["hi"]), "6869 ")
        @Expect(testPrintf("%05x", ["hi"]), "06869")
        @Expect(testPrintf("%.0x", ["abc"]), "")
        @Expect(testPrintf("%5.0x", ["abc"]), "     ")
        @Expect(testPrintf("%05t", [true]), "0true")
        @Expect(testPrintf("%5t", [true]), " true")
        @Expect(testPrintf("%-5t|", [true]), "true |")
        @Expect(testPrintf("%+t", [true]), "true")
        @Expect(testPrintf("%v", [true]), "true")
        @Expect(testPrintf("%#v", [true]), "true")
        @Expect(testPrintf("%v", [false]), "false")
        @Expect(testPrintf("%t", [Int64(1)]), "%!t(int=1)")
        @Expect(testPrintf("%d", [true]), "%!d(bool=true)")
        @Expect(testPrintf("%s", [false]), "%!s(bool=false)")
        @Expect(testPrintf("%v", [()]), "<nil>")
        @Expect(testPrintf("%T", [()]), "<nil>")
        @Expect(testPrintf("%d", [()]), "%!d(<nil>)")
        @Expect(testPrintf("%s", [()]), "%!s(<nil>)")
        @Expect(testPrintf("%7v", [()]), "  <nil>")
        @Expect(testPrintf("%c", [Int64(65)]), "A")
        @Expect(testPrintf("%c", [Int64(128512)]), "😀")
        @Expect(testPrintf("%+c", [Int64(65)]), "A")
        @Expect(testPrintf("%c", [Int64(-1)]), "�")
        @Expect(testPrintf("%c", [Int64(1114112)]), "�")
        @Expect(testPrintf("%c", [Int64(0xD800)]), "�")
        @Expect(testPrintf("%05c", [Int64(65)]), "0000A")
        @Expect(testPrintf("%U", [Int64(65)]), "U+0041")
        @Expect(testPrintf("%#U", [Int64(65)]), "U+0041 'A'")
        @Expect(testPrintf("%U", [Int64(10)]), "U+000A")
        @Expect(testPrintf("%#U", [Int64(10)]), "U+000A")
        @Expect(testPrintf("%U", [Int64(-1)]), "U+FFFFFFFFFFFFFFFF")
        @Expect(testPrintf("%#U", [Int64(-1)]), "U+FFFFFFFFFFFFFFFF")
        @Expect(testPrintf("%U", [Int64(1114112)]), "U+110000")
        @Expect(testPrintf("%#U", [Int64(0xD800)]), "U+D800")
        @Expect(testPrintf("%.6U", [Int64(65)]), "U+000041")
        @Expect(testPrintf("%08U", [Int64(65)]), "  U+0041")
        @Expect(testPrintf("%8U|", [Int64(65)]), "  U+0041|")
        @Expect(testPrintf("%-8U|", [Int64(65)]), "U+0041  |")
        @Expect(testPrintf("%.1f", [Float64(2.25)]), "2.2")
        @Expect(testPrintf("%.1f", [Float64(2.35)]), "2.4")
        @Expect(testPrintf("%.1f", [Float64(2.5)]), "2.5")
        @Expect(testPrintf("%f", [Float64(2.0)]), "2.000000")
        @Expect(testPrintf("%F", [Float64(2.5)]), "2.500000")
        @Expect(testPrintf("%#.0f", [Float64(2.5)]), "2.")
        @Expect(testPrintf("%#.2f", [Float64(2.5)]), "2.50")
        @Expect(testPrintf("%.0f", [Float64(2.5)]), "2")
        @Expect(testPrintf("%e", [Float64(1234.5)]), "1.234500e+03")
        @Expect(testPrintf("%E", [Float64(1234.5)]), "1.234500E+03")
        @Expect(testPrintf("%e", [Float64(0.00012345)]), "1.234500e-04")
        @Expect(testPrintf("%.1e", [Float64(9.99)]), "1.0e+01")
        @Expect(testPrintf("%.0e", [Float64(2.5)]), "2e+00")
        @Expect(testPrintf("%#.0e", [Float64(2.5)]), "2.e+00")
        @Expect(testPrintf("%e", [Float64(0.0)]), "0.000000e+00")
        @Expect(testPrintf("%e", [Float64(1.0e100)]), "1.000000e+100")
        @Expect(testPrintf("%e", [Float64(1.0e-100)]), "1.000000e-100")
        @Expect(testPrintf("%g", [Float64(100000.0)]), "100000")
        @Expect(testPrintf("%g", [Float64(1000000.0)]), "1e+06")
        @Expect(testPrintf("%g", [Float64(0.0001)]), "0.0001")
        @Expect(testPrintf("%g", [Float64(0.00001)]), "1e-05")
        @Expect(testPrintf("%g", [Float64(1234.5)]), "1234.5")
        @Expect(testPrintf("%g", [Float64(0.1)]), "0.1")
        @Expect(testPrintf("%g", [Float64(1.0) / Float64(3.0)]), "0.3333333333333333")
        @Expect(testPrintf("%g", [Float64(100000000.0)]), "1e+08")
        @Expect(testPrintf("%G", [Float64(123456789.0)]), "1.23456789E+08")
        @Expect(testPrintf("%g", [Float64(0.00001234)]), "1.234e-05")
        @Expect(testPrintf("%#g", [Float64(1.2)]), "1.20000")
        @Expect(testPrintf("%#g", [Float64(1000000.0)]), "1.00000e+06")
        @Expect(testPrintf("%#g", [Float64(0.0)]), "0.00000")
        @Expect(testPrintf("%#.3g", [Float64(1.2)]), "1.20")
        @Expect(testPrintf("%#.3g", [Float64(100.0)]), "100.")
        @Expect(testPrintf("%#.3g", [Float64(1234.5)]), "1.23e+03")
        @Expect(testPrintf("%#.3g", [Float64(0.0)]), "0.00")
        @Expect(testPrintf("%.3g", [Float64(1234.5)]), "1.23e+03")
        @Expect(testPrintf("%.3g", [Float64(123.45)]), "123")
        @Expect(testPrintf("%.3g", [Float64(1.2)]), "1.2")
        @Expect(testPrintf("%.3g", [Float64(100.0)]), "100")
        @Expect(testPrintf("%.3g", [Float64(0.00012345)]), "0.000123")
        @Expect(testPrintf("%.0g", [Float64(1.2)]), "1")
        @Expect(testPrintf("%.0g", [Float64(100.0)]), "1e+02")
        @Expect(testPrintf("%.0g", [Float64(0.5)]), "0.5")
        @Expect(testPrintf("%.0g", [Float64(0.0)]), "0")
        @Expect(testPrintf("%#.0g", [Float64(1.2)]), "1.")
        @Expect(testPrintf("%#.0g", [Float64(100.0)]), "1.e+02")
        @Expect(testPrintf("%#.0g", [Float64(0.0)]), "0.")
        @Expect(testPrintf("%#.0g", [Float64(0.5)]), "0.5")
        @Expect(testPrintf("%.2f", [Float64(2.675)]), "2.67")
        @Expect(testPrintf("%.2f", [Float64(1.005)]), "1.00")
        @Expect(testPrintf("%.0f", [Float64(0.5)]), "0")
        @Expect(testPrintf("%.0f", [Float64(1.5)]), "2")
        @Expect(testPrintf("%.2f", [Float64(-2.675)]), "-2.67")
        @Expect(testPrintf("%.0f", [Float64(-0.5)]), "-0")
        @Expect(testPrintf("%.2e", [Float64(1234.5)]), "1.23e+03")
        @Expect(testPrintf("%.3g", [Float64(9.999)]), "10")
        @Expect(testPrintf("%.3g", [Float64(0.0009999)]), "0.001")
        @Expect(testPrintf("%g", [Float64(999999.0)]), "999999")
        @Expect(testPrintf("%g", [Float64(123456.7)]), "123456.7")
        @Expect(testPrintf("%g", [Float64(0.000123456)]), "0.000123456")
        @Expect(testPrintf("%#.4g", [Float64(0.0001234)]), "0.0001234")
        @Expect(testPrintf("%.17g", [Float64(0.1)]), "0.10000000000000001")
        @Expect(testPrintf("%.10f", [Float64(1.0) / Float64(3.0)]), "0.3333333333")
        @Expect(testPrintf("%.5e", [Float64(0.0000123456)]), "1.23456e-05")
        @Expect(testPrintf("%.4g", [Float64(123456.0)]), "1.235e+05")
        @Expect(testPrintf("%.4g", [Float64(12345.6)]), "1.235e+04")
        @Expect(testPrintf("%G", [Float64(0.00001)]), "1E-05")
        @Expect(testPrintf("%G", [Float64(1000000.0)]), "1E+06")
        @Expect(testPrintf("%v", [Float64(1234567.0)]), "1.234567e+06")
        @Expect(testPrintf("%v", [Float64(0.000123456)]), "0.000123456")
        @Expect(testPrintf("%8.2f", [Float64(2.5)]), "    2.50")
        @Expect(testPrintf("%+08.2f", [Float64(2.5)]), "+0002.50")
        @Expect(testPrintf("%08.2f", [Float64(-2.5)]), "-0002.50")
        @Expect(testPrintf("%-8.2f|", [Float64(2.5)]), "2.50    |")
        @Expect(testPrintf("%018.2f", [Float64(2.5)]), "000000000000002.50")
        @Expect(testPrintf("%018.2f", [Float64(-2.5)]), "-00000000000002.50")
        let negativeZero: Float64 = -0.0
        @Expect(testPrintf("%v", [negativeZero]), "-0")
        @Expect(testPrintf("%f", [negativeZero]), "-0.000000")
        @Expect(testPrintf("%+v", [negativeZero]), "-0")
        @Expect(testPrintf("% v", [negativeZero]), "-0")
        @Expect(testPrintf("%05.1f", [negativeZero]), "-00.0")
        let zeroValue: Float64 = 0.0
        let posInf: Float64 = 1.0 / zeroValue
        let negInf: Float64 = -1.0 / zeroValue
        let nan: Float64 = zeroValue / zeroValue
        @Expect(testPrintf("%f", [posInf]), "+Inf")
        @Expect(testPrintf("%f", [negInf]), "-Inf")
        @Expect(testPrintf("%f", [nan]), "NaN")
        @Expect(testPrintf("%+f", [nan]), "+NaN")
        @Expect(testPrintf("% f", [nan]), " NaN")
        @Expect(testPrintf("% f", [posInf]), " Inf")
        @Expect(testPrintf("% v", [posInf]), " Inf")
        @Expect(testPrintf("%v", [posInf]), "+Inf")
        @Expect(testPrintf("%v", [negInf]), "-Inf")
        @Expect(testPrintf("%v", [nan]), "NaN")
        @Expect(testPrintf("%+v", [nan]), "NaN")
        @Expect(testPrintf("%08.2f", [nan]), "     NaN")
        @Expect(testPrintf("%08.2f", [posInf]), "    +Inf")
        @Expect(testPrintf("%v", [Float64(2.5)]), "2.5")
        @Expect(testPrintf("%+v", [Float64(2.5)]), "2.5")
        @Expect(testPrintf("%#v", [Float64(2.5)]), "2.5")
        @Expect(testPrintf("% v", [Float64(2.5)]), " 2.5")
        @Expect(testPrintf("%.f", [Float64(2.5)]), "2")
        let f32OneTenth: Float32 = Float32(1.0) / Float32(10.0)
        @Expect(testPrintf("%v", [f32OneTenth]), "0.1")
        @Expect(testPrintf("%f", [f32OneTenth]), "0.100000")
        @Expect(testPrintf("%.1f", [f32OneTenth]), "0.1")
        @Expect(testPrintf("%g", [f32OneTenth]), "0.1")
        @Expect(testPrintf("%*d", [Int64(5), Int64(7)]), "    7")
        @Expect(testPrintf("%*d", [Int64(-5), Int64(7)]), "7    ")
        @Expect(testPrintf("%*d", [Int64(0), Int64(7)]), "7")
        @Expect(testPrintf("%*d", ["x", Int64(7)]), "%!(BADWIDTH)7")
        @Expect(testPrintf("%*d", [testBigUInt(), Int64(7)]), "%!(BADWIDTH)7")
        @Expect(testPrintf("%*d", emptyArgs), "%!(BADWIDTH)%!d(MISSING)")
        @Expect(testPrintf("%*d", [Int64(1000001), Int64(7)]), "%!(BADWIDTH)7")
        @Expect(testPrintf("%*d", [Int64(-1000001), Int64(7)]), "%!(BADWIDTH)7")
        @Expect(testPrintf("%[1]d", [Int64(1)]), "1")
        @Expect(testPrintf("%[2]d", [Int64(2), Int64(1)]), "1")
        @Expect(testPrintf("%[2]d %[1]d", [Int64(1), Int64(2)]), "2 1")
        @Expect(testPrintf("%[2]*[1]d", [Int64(2), Int64(5)]), "    2")
        @Expect(testPrintf("%[3]*.[2]*[1]f", [Float64(12.0), Int64(2), Int64(6)]), " 12.00")
        @Expect(testPrintf("%[1]*.[2]*[3]f", [Int64(6), Int64(2), Float64(12.0)]), " 12.00")
        @Expect(testPrintf("%[1]*[3]f", [Int64(10), Int64(99), Float64(12.0)]), " 12.000000")
        @Expect(testPrintf("%.[1]*[3]f", [Int64(6), Int64(99), Float64(12.0)]), "12.000000")
        @Expect(testPrintf("%[1]*.[3]f", [Int64(6), Int64(3), Float64(12.0)]), "    12")
        @Expect(testPrintf("%d %d %d %#[1]o %#o %#o", [Int64(11), Int64(12), Int64(13)]), "11 12 13 013 014 015")
        @Expect(testPrintf("%1[2]d", [Int64(1), Int64(2)]), "2")
        @Expect(testPrintf("%[1]d %[1]d", [Int64(7)]), "7 7")
        @Expect(testPrintf("%[1]s %[2]d", ["hi", Int64(7)]), "hi 7")
        @Expect(testPrintf("%[1]*d", [Int64(3), Int64(7)]), "  7")
        @Expect(testPrintf("%*[1]d", [Int64(3), Int64(7)]), "  3")
        @Expect(testPrintf("%[1]%", [Int64(7)]), "%")
        @Expect(testPrintf("%[1]*[1]d", [Int64(3)]), "  3")
        @Expect(testPrintf("%[d", [Int64(2), Int64(1)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[12x", [Int64(7)]), "%!x(BADINDEX)")
        @Expect(testPrintf("%]d", [Int64(2), Int64(1)]), "%!](int=2)d%!(EXTRA int=1)")
        @Expect(testPrintf("%[]d", [Int64(2), Int64(1)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[-3]d", [Int64(2), Int64(1)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[99]d", [Int64(2), Int64(1)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[0]d", [Int64(7)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[3]", [Int64(2), Int64(1)]), "%!(NOVERB)")
        @Expect(testPrintf("%[1].2d", [Int64(5), Int64(6)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[1]2d", [Int64(2), Int64(1)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%[1]5d", [Int64(7)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%5[1]d", [Int64(7)]), "    7")
        @Expect(testPrintf("%5[2]d", [Int64(7)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%3.[2]d", [Int64(7)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%.[2]d", [Int64(7)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%d %d %d %#[1]o %#o %#o %#o", [Int64(11), Int64(12), Int64(13)]), "11 12 13 013 014 015 %!o(MISSING)")
        @Expect(testPrintf("%[5]d %[2]d %d", [Int64(1), Int64(2), Int64(3)]), "%!d(BADINDEX) 2 3")
        @Expect(testPrintf("%d %[3]d %d", [Int64(1), Int64(2)]), "1 %!d(BADINDEX) 2")
        @Expect(testPrintf("%[2]%d", [Int64(7)]), "%d")
        @Expect(testPrintf("%[2]*d", [Int64(3), Int64(7)]), "%!d(MISSING)")
        @Expect(testPrintf("%[1]+d", [Int64(7)]), "%!+(int=7)d")
        @Expect(testPrintf("%[1][2]d", [Int64(1), Int64(2)]), "%![(int=1)2]d")
        @Expect(testPrintf("%[2147483648]d", [Int64(7)]), "%!d(BADINDEX)")
        @Expect(testPrintf("%2147483648d", [Int64(42)]), "%!(NOVERB)%!(EXTRA int=42)")
        let kindNames: Array<String> = ["int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64"]
        for (kind in kindNames) {
            @Expect(testPrintf("%*d", [testSmallNumber(kind), Int64(7)]), "  7")
        }
        @Expect(testPrintf("%d", [testSmallNumber("int8")]), "3")
        @Expect(testPrintf("%d", [testSmallNumber("int16")]), "3")
        @Expect(testPrintf("%d", [testSmallNumber("int32")]), "3")
        @Expect(testPrintf("%d", [testSmallNumber("uint8")]), "3")
        @Expect(testPrintf("%d", [testSmallNumber("uint16")]), "3")
        @Expect(testPrintf("%d", [testSmallNumber("uint32")]), "3")
        @Expect(testPrintf("%s", [Int64(-5)]), "%!s(int=-5)")
        @Expect(testPrintf("%q", ["\u{0000}"]), "\"\\x00\"")
        @Expect(testPrintf("%U", [Int64(0)]), "U+0000")
        @Expect(testPrintf("%s", [nan]), "%!s(float64=NaN)")
        @Expect(testPrintf("%s", [posInf]), "%!s(float64=+Inf)")
        @Expect(testPrintf("%s", [negInf]), "%!s(float64=-Inf)")
        @Expect(testPrintf("%.*f", [Int64(2), Float64(2.256)]), "2.26")
        @Expect(testPrintf("%.*f", [Int64(1), Float64(2.25)]), "2.2")
        @Expect(testPrintf("%.*f", [Int64(-2), Float64(2.25)]), "%!(BADPREC)2.250000")
        @Expect(testPrintf("%.*f", ["x", Float64(2.25)]), "%!(BADPREC)2.250000")
        @Expect(testPrintf("%.*f", [Int64(2)]), "%!f(MISSING)")
        @Expect(testPrintf("%.*f", emptyArgs), "%!(BADPREC)%!f(MISSING)")
        @Expect(testPrintf("%s %s", ["a"]), "a %!s(MISSING)")
        @Expect(testPrintf("%z", emptyArgs), "%!z(MISSING)")
        @Expect(testPrintf("%", emptyArgs), "%!(NOVERB)")
        @Expect(testPrintf("%!", emptyArgs), "%!!(MISSING)")
        @Expect(testPrintf("plain", emptyArgs), "plain")
        @Expect(testPrintf("", emptyArgs), "")
        @Expect(testPrintf("%5%", emptyArgs), "%")
        @Expect(testPrintf("%%%", emptyArgs), "%%!(NOVERB)")
        @Expect(testPrintf("%d", [Int64(7), Int64(8)]), "7%!(EXTRA int=8)")
        @Expect(testPrintf("hello %d", [Int64(1), Int64(2), Int64(3)]), "hello 1%!(EXTRA int=2, int=3)")
        @Expect(testPrintf("x", [Int64(8), "a"]), "x%!(EXTRA int=8, string=a)")
        @Expect(testPrintf("x", [()]), "x%!(EXTRA <nil>)")
        @Expect(testPrintf("%T", ["s"]), "string")
        @Expect(testPrintf("%T", [true]), "bool")
        @Expect(testPrintf("%T", [Int64(7)]), "int")
        @Expect(testPrintf("%T", [Int8(3)]), "int8")
        @Expect(testPrintf("%T", [Int16(3)]), "int16")
        @Expect(testPrintf("%T", [Int32(3)]), "int32")
        @Expect(testPrintf("%T", [UInt64(3)]), "uint64")
        @Expect(testPrintf("%T", [UInt8(3)]), "uint8")
        @Expect(testPrintf("%T", [UInt16(3)]), "uint16")
        @Expect(testPrintf("%T", [UInt32(3)]), "uint32")
        @Expect(testPrintf("%T", [Float64(1.5)]), "float64")
        @Expect(testPrintf("%T", [Float32(1.5)]), "float32")
        let ints: Array<Int64> = [1, 2]
        let strings: Array<String> = ["a"]
        let uints: Array<UInt64> = [1u64]
        let f64s: Array<Float64> = [1.5]
        let f32s: Array<Float32> = [Float32(1.5)]
        let bytes: Array<Byte> = [255, 0, 16]
        let mapData = testAnyMapOf([("a", Int64(1))])
        @Expect(testPrintf("%T", [ints]), "[]int")
        @Expect(testPrintf("%T", [strings]), "[]string")
        @Expect(testPrintf("%T", [uints]), "[]uint64")
        @Expect(testPrintf("%T", [f64s]), "[]float64")
        @Expect(testPrintf("%T", [f32s]), "[]float32")
        @Expect(testPrintf("%T", [bytes]), "[]uint8")
        @Expect(testPrintf("%T", [mapData]), "map[string]interface {}")
        @Expect(testPrintf("%T", [r'a']), "value")
        @Expect(testPrintf("%v", [ints]), "[1 2]")
        @Expect(testPrintf("%v", [strings]), "[a]")
        @Expect(testPrintf("%v", [mapData]), "map[a:1]")
        @Expect(testPrintf("%v", [bytes]), "[255 0 16]")
        @Expect(testPrintf("%s", [ints]), "%!s([]int=[1 2])")
        @Expect(testPrintf("%x", [bytes]), "ff0010")
        @Expect(testPrintf("%X", [bytes]), "FF0010")
        @Expect(testPrintf("%s", [bytes]), "%!s([]uint8=[255 0 16])")
        @Expect(testPrintf("%v", [Float32(3.5)]), "3.5")
    }

    @TestCase
    func testTemplateSliceAndEscaping(): Unit {
        let f = Faker(9321)
        @Expect(f.template("{{html `<a href=\"x\">&'`}}"), "&lt;a href=&#34;x&#34;&gt;&amp;&#39;")
        @Expect(f.template("{{html \"\\u0000\\t\\n\\r\"}}"), "\u{FFFD}\t\n\r")
        @Expect(f.template("{{html}}"), "")
        @Expect(f.template("{{js}}"), "")
        @Expect(f.template("{{urlquery}}"), "")
        @Expect(f.template("{{html \"a\" 1 true}}"), "a1 true")
        @Expect(f.template("{{html 1 2}}"), "1 2")
        @Expect(f.template("{{\"a<b\" | html}}"), "a&lt;b")
        @Expect(f.template("{{js \"<a>\"}}"), "\\u003Ca\\u003E")
        @Expect(f.template("{{\"a b\" | urlquery}}"), "a+b")
        @Expect(f.template("{{urlquery \"a b\" \"c&d\"}}"), "a+bc%26d")
        @Expect(templateJsEscape("a\"b'c\\d<e>f&g=h\ni\r\t"), "a\\\"b\\'c\\\\d\\u003Ce\\u003Ef\\u0026g\\u003Dh\\u000Ai\\u000D\\u0009")
        @Expect(templateJsEscape("é\u{0085}\u{00A0}\u{2028}\u{2029}\u{200B}"), "é\\u0085\\u00A0\\u2028\\u2029\\u200B")
        @Expect(templateJsEscape("\u{0}\u{0085}\u{00A0}\u{00AD}\u{200B}\u{202A}\u{2060}\u{FEFF}\u{FFF9}\u{E000}\u{E0001}\u{F0000}\u{100000}"), "\\u0000\\u0085\\u00A0\\u00AD\\u200B\\u202A\\u2060\\uFEFF\\uFFF9\\uE000\\uE0001\\uF0000\\u100000")
        @Expect(templateJsEscape("é\u{3002}\u{1F600}"), "é\u{3002}\u{1F600}")
        @Expect(templateUrlQueryEscape("a b+c&d=e/f?g#h~i_j-k.l*!()'"), "a+b%2Bc%26d%3De%2Ff%3Fg%23h~i_j-k.l%2A%21%28%29%27")
        @Expect(templateUrlQueryEscape("\u{0}é"), "%00%C3%A9")
        @Expect(f.template("{{slice \"abcdef\" 1 4}}"), "bcd")
        @Expect(f.template("{{slice \"abcdef\" 2}}"), "cdef")
        @Expect(f.template("{{slice \"abcdef\"}}"), "abcdef")
        @Expect(f.template("{{slice \"abcdef\" 3}}"), "def")
        @Expect(f.template("{{slice \"abcdef\" 6 6}}"), "")
        @Expect(f.template("{{slice \"héllo\" 1 3}}"), "é")
        @Expect(testTemplateCatch(f, "{{slice \"é\" 0 1}}").contains("not valid UTF-8"), true)
        @Expect(f.template("{{slice (SliceInt 1 2 3 4) 1 3}}"), "[2 3]")
        @Expect(f.template("{{slice (SliceInt 1 2 3 4) 2}}"), "[3 4]")
        @Expect(f.template("{{slice (SliceInt 1 2 3 4)}}"), "[1 2 3 4]")
        @Expect(f.template("{{slice (SliceString \"a\" \"b\" \"c\") 1}}"), "[b c]")
        @Expect(f.template("{{slice (SliceInt 1 2 3 4) 1 2 3}}"), "[2]")
        @Expect(f.template("{{slice (SliceInt 1 2 3 4) 1 2 2}}"), "[2]")
        let opts = TemplateOptions(funcs: testDocumentFuncs())
        let kinds: Array<String> = ["int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64"]
        for (kind in kinds) {
            @Expect(f.template("{{slice \"abcdef\" (Small \"${kind}\")}}", options: opts), "def")
        }
        @Expect(testTemplateCatchOpts(f, "{{slice \"abc\" (BigUInt)}}", opts).contains("index out of range"), true)
        let mapData = testAnyMapOf([("a", Int64(1))])
        @Expect(testTemplateCatch(f, "{{slice}}").contains("wrong number of args"), true)
        @Expect(testTemplateCatch(f, "{{slice nil}}").contains("slice of untyped nil"), true)
        @Expect(testTemplateCatch(f, "{{slice (SliceInt 1 2 3) 1 2 3 4}}").contains("too many slice indexes: 4"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" 1 2 3}}").contains("cannot 3-index slice a string"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" -1}}").contains("index out of range: -1"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" 4}}").contains("index out of range: 4"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" 2 1}}").contains("invalid slice index: 2 > 1"), true)
        @Expect(testTemplateCatch(f, "{{slice (SliceInt 1 2 3) 2 1 3}}").contains("invalid slice index: 2 > 1"), true)
        @Expect(testTemplateCatch(f, "{{slice (SliceInt 1 2 3) 1 1 0}}").contains("invalid slice index: 1 > 0"), true)
        @Expect(testTemplateCatch(f, "{{slice (SliceInt 1 2 3) 1 2 4}}").contains("index out of range: 4"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" \"1\"}}").contains("cannot index slice/array with type string"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" 1.5}}").contains("cannot index slice/array with type float64"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" true}}").contains("cannot index slice/array with type bool"), true)
        @Expect(testTemplateCatch(f, "{{slice \"abc\" nil}}").contains("cannot index slice/array with nil"), true)
        @Expect(testTemplateCatchOpts(f, "{{slice \"abc\" (Small \"float32\")}}", opts).contains("cannot index slice/array with type float32"), true)
        @Expect(testTemplateCatchOpts(f, "{{slice \"abc\" (Float64List)}}", opts).contains("cannot index slice/array with type value"), true)
        @Expect(testTemplateCatchOpts(f, "{{slice \"abc\" .Data}}", TemplateOptions(data: mapData)).contains("cannot index slice/array with type map"), true)
        @Expect(testTemplateCatch(f, "{{slice 5 0}}").contains("can't slice item"), true)
        @Expect(testTemplateCatchOpts(f, "{{slice .Data 0}}", TemplateOptions(data: mapData)).contains("can't slice item of type map"), true)
    }

    @TestCase
    func testTemplateUnicodeCase(): Unit {
        let f = Faker(9322)
        @Expect(f.template("{{ToUpper \"héllo ß ﬃ ı ǳ straße\"}}"), "HÉLLO ß ﬃ I Ǳ STRAßE")
        @Expect(f.template("{{ToLower \"HÉLLO İ ẞ Σ ΟΣ ΟΣΑ\"}}"), "héllo i ß σ οσ οσα")
        @Expect(templateUpperText("abc"), "ABC")
        @Expect(templateLowerText("İABC"), "iabc")
    }

    @TestCase
    func testEmailTextAndLookup(): Unit {
        let f = Faker(9314)
        let body = f.emailText()
        @Assert(body.startsWith("\nSubject: "))
        @Assert(body.contains(" from "))
        @Assert(body.contains("\n\nDear "))
        @Assert(body.contains("@"))
        @Assert(body.endsWith("\n"))
        let lines = body.split("\n")
        @Assert(lines.size >= 20)
        let again = Faker(9314).emailText(options: EmailOptions())
        @Expect(body, again)
        var greetings = false
        var hello = false
        var hi = false
        for (seed in 1u64..=120u64) {
            let sample = Faker(seed).emailText()
            if (sample.contains("Subject: Greetings from")) {
                greetings = true
            }
            if (sample.contains("Subject: Hello from")) {
                hello = true
            }
            if (sample.contains("Subject: Hi from")) {
                hi = true
            }
        }
        @Assert(greetings && hello && hi)
        let viaTemplate = f.template("{{EmailText nil}}")
        @Assert(viaTemplate.startsWith("\nSubject: "))
        let viaTemplateNoArg = f.template("{{EmailText}}")
        @Assert(viaTemplateNoArg.contains("\n\nDear "))
        @Expect(testTemplateCatch(f, "{{EmailText 1}}").contains("want nil or no args"), true)
        let info = testInfoOf(getFuncLookup("email_text"))
        @Expect(info.category, "template")
        @Expect(info.display, "Random text email Document")
        @Expect(info.output, "string")
        @Expect(info.params.size, 0)
        let lookupBody = testAnyAsString(callLookupGenerate(f, info, newMapParams()))
        @Assert(lookupBody.startsWith("\nSubject: "))
        @Assert(lookupBody.contains("\n\nDear "))
    }

}
