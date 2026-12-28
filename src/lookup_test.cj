package gofakeit4cj

import std.collection.HashMap
import std.unittest.*
import std.unittest.testmacro.*

// Tests for the lookup registry (src/lookup.cj).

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

@Test
class LookupTest {
    @TestCase
    func testMapParams(): Unit {
        let params = newMapParams()
        @Expect(params.size(), 0)
        params.add("count", "3")
        params.add("count", "5")
        params.add("name", "cj")
        @Expect(params.size(), 2)
        @Expect(params.get("count").size, 2)
        @Expect(params.get("count")[0], "3")
        @Expect(params.get("count")[1], "5")
        @Expect(params.get("name")[0], "cj")
        @Expect(params.get("missing").size, 0)
    }

    @TestCase
    func testParamInfoAndField(): Unit {
        let defaults = Param()
        @Expect(defaults.field, "")
        @Expect(defaults.paramType, "")
        @Assert(!defaults.optional)
        let custom = Param(field: "count", display: "Count", paramType: "int", optional: true, defaultValue: "5", options: ["1", "3"], description: "how many")
        @Expect(custom.field, "count")
        @Expect(custom.display, "Count")
        @Expect(custom.paramType, "int")
        @Assert(custom.optional)
        @Expect(custom.defaultValue, "5")
        @Expect(custom.options[1], "3")
        @Expect(custom.description, "how many")

        let emptyInfo = Info()
        @Expect(emptyInfo.display, "")
        @Expect(emptyInfo.category, "")
        @Expect(emptyInfo.aliases.size, 0)
        @Expect(emptyInfo.keywords.size, 0)
        @Expect(emptyInfo.params.size, 0)
        @Assert(emptyInfo.generate.isNone())
        // The None branch of testGenerateOf is covered here.
        @Expect(testAnyAsString(testGenerateOf(emptyInfo)(Faker(1), None, emptyInfo)), "missing")
        let fullInfo = Info(display: "D", category: "c", description: "desc", example: "ex", output: "string", aliases: ["a"], keywords: ["k"], contentType: "application/json", params: [custom], generate: Some({f, m, i => "ok"}))
        @Expect(fullInfo.display, "D")
        @Expect(fullInfo.category, "c")
        @Expect(fullInfo.description, "desc")
        @Expect(fullInfo.example, "ex")
        @Expect(fullInfo.output, "string")
        @Expect(fullInfo.aliases[0], "a")
        @Expect(fullInfo.keywords[0], "k")
        @Expect(fullInfo.contentType, "application/json")
        @Expect(fullInfo.params[0].field, "count")
        @Assert(fullInfo.generate.isSome())
        @Expect(testAnyAsString(testGenerateOf(fullInfo)(Faker(1), None, fullInfo)), "ok")

        let plainField = Field(name: "n", function: "f")
        @Expect(plainField.name, "n")
        @Expect(plainField.function, "f")
        @Expect(plainField.params.size(), 0)
        let params = newMapParams()
        params.add("x", "1")
        let paramField = Field(name: "m", function: "g", params: params)
        @Expect(paramField.params.get("x")[0], "1")
        // Fallback branches of the Any helpers.
        @Expect(testAnyAsString(42), "")
        @Expect(testAnyAsField("not a field").name, "")
    }

    @TestCase
    func testRegistryLifecycleAndRandomSimpleFunc(): Unit {
        let f = Faker(8001)
        let simple = Info(display: "Greeting", category: "test", description: "says hi", output: "string", generate: Some({faker, m, info => "hello"}))
        addFuncLookup("zt_lookup_simple", simple)
        @Expect(simple.contentType, "text/plain")
        let fetched = testInfoOf(getFuncLookup("zt_lookup_simple"))
        @Expect(fetched.display, "Greeting")
        @Expect(fetched.contentType, "text/plain")

        let withParams = Info(category: "test", contentType: "application/json", params: [Param(field: "x", paramType: "int", defaultValue: "1")], generate: Some({faker, m, info => 42}))
        addFuncLookup("zt_lookup_params", withParams)
        let fetchedParams = testInfoOf(getFuncLookup("zt_lookup_params"))
        @Expect(fetchedParams.contentType, "application/json")
        @Expect(fetchedParams.params.size, 1)

        // Overwriting an existing entry replaces the previous metadata and callback.
        addFuncLookup("zt_lookup_simple", Info(display: "Hi2", generate: Some({faker, m, info => "hi2"})))
        let overwritten = testInfoOf(getFuncLookup("zt_lookup_simple"))
        @Expect(overwritten.display, "Hi2")
        let overwrittenGenerate = testGenerateOf(overwritten)
        @Expect(testAnyAsString(overwrittenGenerate(f, None, overwritten)), "hi2")

        // Only entries without params take part in random simple selection, and the pick is seed-stable.
        addFuncLookup("zt_lookup_simple_b", Info(generate: Some({faker, m, info => "b"})))
        let first = getRandomSimpleFunc(Faker(8002))
        let second = getRandomSimpleFunc(Faker(8002))
        @Expect(first[0], second[0])
        @Expect(first[1].params.size, 0)
        @Assert(getFuncLookup(first[0]).isSome())
        for (seed in 0..30) {
            @Assert(getRandomSimpleFunc(Faker(UInt64(9000 + seed)))[0] != "zt_lookup_params")
        }

        // Internal "fields" entry generates a Field using a random simple lookup name.
        let fieldsInfo = testInfoOf(getFuncLookup("fields"))
        @Expect(fieldsInfo.output, "gofakeit.Field")
        let fieldsGenerate = testGenerateOf(fieldsInfo)
        let generated = testAnyAsField(fieldsGenerate(f, None, fieldsInfo))
        @Expect(generated.function, generated.name)
        @Assert(getFuncLookup(generated.name).isSome())

        // Removal, double removal and the protected internal entry.
        removeFuncLookup("zt_lookup_simple")
        @Assert(getFuncLookup("zt_lookup_simple").isNone())
        removeFuncLookup("zt_lookup_simple")
        removeFuncLookup("zt_lookup_simple_b")
        removeFuncLookup("zt_lookup_params")
        removeFuncLookup("fields")
        @Assert(getFuncLookup("fields").isSome())

        // Empty registry throws instead of panicking.
        var emptyThrew = false
        try {
            pickRandomSimpleLookup(HashMap<String, Info>(), f)
        } catch (e: IllegalStateException) {
            emptyThrew = true
        }
        @Assert(emptyThrew)
    }

    @TestCase
    func testBuiltinMetadataAndGenerate(): Unit {
        let firstname = testInfoOf(getFuncLookup("firstname"))
        @Expect(firstname.display, "First Name")
        @Expect(firstname.category, "person")
        @Expect(firstname.output, "string")
        @Expect(firstname.example, "Markus")
        @Expect(firstname.contentType, "text/plain")
        @Assert(firstname.description.size > 0)
        @Assert(firstname.aliases.size >= 5)
        @Assert(firstname.keywords.size >= 5)
        @Expect(firstname.params.size, 0)
        let generate = testGenerateOf(firstname)
        let valueA = testAnyAsString(generate(Faker(8100), None, firstname))
        let valueB = testAnyAsString(generate(Faker(8100), None, firstname))
        @Expect(valueA, valueB)
        @Assert(valueA.size > 0)

        let addressInfo = testInfoOf(getFuncLookup("address"))
        let addressGenerate = testGenerateOf(addressInfo)
        let address = testAnyAsAddressInfo(addressGenerate(Faker(8101), None, addressInfo))
        @Assert(address.city.size > 0)
        // Covers the fallback branch of testAnyAsAddressInfo.
        @Expect(testAnyAsAddressInfo("not an address").city, "")

        let unknown = getFuncLookup("unknown_lookup")
        @Assert(unknown.isNone())
        // Custom entries can override a builtin and restore it afterwards.
        let original = testInfoOf(getFuncLookup("firstname"))
        addFuncLookup("firstname", Info(display: "Override", generate: Some({faker, m, info => "x"})))
        @Expect(testInfoOf(getFuncLookup("firstname")).display, "Override")
        removeFuncLookup("firstname")
        @Assert(getFuncLookup("firstname").isNone())
        addFuncLookup("firstname", original)
        @Expect(testInfoOf(getFuncLookup("firstname")).display, "First Name")
    }

    @TestCase
    func testRequireRegisteredInfoThrows(): Unit {
        var threw = false
        try {
            requireRegisteredInfo(HashMap<String, Info>(), "missing")
        } catch (e: IllegalStateException) {
            threw = true
        }
        @Assert(threw)
    }
}
