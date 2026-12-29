package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.ArrayList
import std.collection.HashMap
import std.convert.Parsable
import std.time.DateTime
import std.unittest.*
import std.unittest.testmacro.*

// Tests for Info getters (src/lookup_getters.cj), complex lookup generators
// (src/lookup_generators.cj) and the JSON value helpers (src/json_value.cj).

func testGettersInfo(): Info {
    return Info(display: "Getters", output: "string", params: [
        Param(field: "s", display: "S", paramType: "string", defaultValue: "abc"),
        Param(field: "slist", display: "SL", paramType: "[]string", defaultValue: "[a,b]"),
        Param(field: "elist", display: "EL", paramType: "[]int", defaultValue: "[]"),
        Param(field: "eslist", display: "ESL", paramType: "[]string", defaultValue: "[]"),
        Param(field: "req", display: "R", paramType: "string"),
        Param(field: "b", display: "B", paramType: "bool", defaultValue: "true"),
        Param(field: "i", display: "I", paramType: "int", defaultValue: "42"),
        Param(field: "u", display: "U", paramType: "uint", defaultValue: "7"),
        Param(field: "f", display: "F", paramType: "float", defaultValue: "1.5"),
        Param(field: "ia", display: "IA", paramType: "[]int", defaultValue: "[1,2]"),
        Param(field: "ua", display: "UA", paramType: "[]uint", defaultValue: "[3,4]"),
        Param(field: "fa", display: "FA", paramType: "[]float", defaultValue: "[1.5,2.5]")
    ])
}

func testOptionalParams(kind: String, value: String): MapParams {
    let params = newMapParams()
    params.add(kind, value)
    return params
}

@Test
class LookupComplexTest {
    @TestCase
    func testInfoGettersDefaults(): Unit {
        let info = testGettersInfo()
        @Expect(info.getString(None, "s"), "abc")
        @Expect(info.getString(None, "slist"), "a")
        let slist = info.getStringArray(None, "slist")
        @Expect(slist.size, 2)
        @Expect(slist[1], "b")
        @Expect(info.getString(Some(newMapParams()), "s"), "abc")
        @Expect(info.getBool(None, "b"), true)
        @Expect(info.getInt(None, "i"), 42)
        @Expect(info.getInt(Some(newMapParams()), "i"), 42)
        @Expect(info.getUint(None, "u"), 7)
        @Expect(info.getFloat64(None, "f"), 1.5)
        @Expect(Float64(info.getFloat32(None, "f")), 1.5)
        let ints = info.getIntArray(None, "ia")
        @Expect(ints.size, 2)
        @Expect(ints[1], 2)
        let uints = info.getUintArray(None, "ua")
        @Expect(uints[0], 3)
        let floats = info.getFloat32Array(None, "fa")
        @Expect(Float64(floats[1]), 2.5)
        let (param, values) = info.getField(None, "slist")
        @Expect(param.field, "slist")
        @Expect(values.size, 2)
        @Expect(info.getStringArray(Some(newMapParams()), "eslist").size, 0)
    }

    @TestCase
    func testInfoGettersWithMap(): Unit {
        let info = testGettersInfo()
        let params = newMapParams()
        params.add("s", "xyz")
        params.add("slist", "only")
        params.add("slist", "two")
        params.add("b", "1")
        params.add("i", "-5")
        params.add("u", "9")
        params.add("f", "2.5")
        params.add("ia", "5")
        params.add("ua", "6")
        params.add("fa", "3.5")
        @Expect(info.getString(Some(params), "s"), "xyz")
        let slist = info.getStringArray(Some(params), "slist")
        @Expect(slist.size, 2)
        @Expect(slist[1], "two")
        @Expect(info.getBool(Some(params), "b"), true)
        @Expect(info.getInt(Some(params), "i"), -5)
        @Expect(info.getUint(Some(params), "u"), 9)
        @Expect(info.getFloat64(Some(params), "f"), 2.5)
        @Expect(Float64(info.getFloat32(Some(params), "f")), 2.5)
        @Expect(info.getIntArray(Some(params), "ia")[0], 5)
        @Expect(info.getUintArray(Some(params), "ua")[0], 6)
        @Expect(Float64(info.getFloat32Array(Some(params), "fa")[0]), 3.5)
        let trueValues = ["t", "T", "true", "TRUE", "True"]
        for (value in trueValues) {
            @Expect(info.getBool(Some(testOptionalParams("b", value)), "b"), true)
        }
        let falseValues = ["0", "f", "F", "false", "FALSE", "False"]
        for (value in falseValues) {
            @Expect(info.getBool(Some(testOptionalParams("b", value)), "b"), false)
        }
    }

    @TestCase
    func testInfoGettersMissingAndEmpty(): Unit {
        let info = testGettersInfo()
        var thrown = 0
        try {
            info.getString(None, "nope")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find param field nope")
        }
        try {
            info.getString(None, "req")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: req")
        }
        try {
            info.getString(Some(newMapParams()), "req")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: req")
        }
        @Expect(thrown, 3)
    }

    @TestCase
    func testInfoGettersEmptyList(): Unit {
        let info = testGettersInfo()
        var thrown = 0
        try {
            info.getString(None, "eslist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: eslist")
        }
        try {
            info.getBool(None, "elist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "elist field could not parse to bool value")
        }
        try {
            info.getInt(None, "elist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "elist field could not parse to int value")
        }
        try {
            info.getUint(None, "elist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "elist field could not parse to int value")
        }
        try {
            info.getFloat64(None, "elist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "elist field could not parse to float value")
        }
        try {
            info.getFloat32(None, "elist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "elist field could not parse to float value")
        }
        @Expect(thrown, 6)
    }

    @TestCase
    func testInfoGettersParseErrors(): Unit {
        let info = testGettersInfo()
        var thrown = 0
        try {
            info.getBool(None, "s")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "s field could not parse to bool value")
        }
        try {
            info.getInt(None, "s")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "s field could not parse to int value")
        }
        try {
            info.getUint(None, "s")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "s field could not parse to int value")
        }
        try {
            info.getUint(Some(testOptionalParams("u", "9223372036854775808")), "u")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "u field could not parse to int value")
        }
        try {
            info.getFloat32(None, "s")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "s field could not parse to float value")
        }
        try {
            info.getFloat64(None, "s")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "s field could not parse to float value")
        }
        try {
            info.getIntArray(None, "slist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "a value could not parse to int")
        }
        try {
            info.getUintArray(None, "slist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "a value could not parse to uint")
        }
        try {
            info.getUintArray(Some(testOptionalParams("ua", "9223372036854775808")), "ua")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "9223372036854775808 value could not parse to uint")
        }
        try {
            info.getFloat32Array(None, "slist")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "a value could not parse to float")
        }
        @Expect(thrown, 10)
    }

    @TestCase
    func testLookupRanges(): Unit {
        let f = Faker(8001)
        let lat = testInfoOf(getFuncLookup("latituderange"))
        let latParams = newMapParams()
        latParams.add("min", "10")
        latParams.add("max", "20")
        let latValue = testFormatFloat64(callLookupGenerate(f, lat, latParams))
        @Assert(latValue >= 10.0 && latValue <= 20.0)
        @Assert(testFormatFloat64(testGenerateOf(lat)(f, None, lat)) >= 0.0)
        let lon = testInfoOf(getFuncLookup("longituderange"))
        let lonParams = newMapParams()
        lonParams.add("min", "100")
        lonParams.add("max", "110")
        let lonValue = testFormatFloat64(callLookupGenerate(f, lon, lonParams))
        @Assert(lonValue >= 100.0 && lonValue <= 110.0)
        @Assert(testFormatFloat64(testGenerateOf(lon)(f, None, lon)) >= 0.0)
        let f32 = testInfoOf(getFuncLookup("float32range"))
        let f32Params = newMapParams()
        f32Params.add("min", "1")
        f32Params.add("max", "2")
        let f32Value = testFormatFloat32(callLookupGenerate(f, f32, f32Params))
        @Assert(f32Value >= 1.0 && f32Value <= 2.0)
        let f64 = testInfoOf(getFuncLookup("float64range"))
        let f64Params = newMapParams()
        f64Params.add("min", "1.5")
        f64Params.add("max", "2.5")
        let f64Value = testFormatFloat64(callLookupGenerate(f, f64, f64Params))
        @Assert(f64Value >= 1.5 && f64Value <= 2.5)
        let price = testInfoOf(getFuncLookup("price"))
        let priceParams = newMapParams()
        priceParams.add("min", "5")
        priceParams.add("max", "6")
        let priceValue = testFormatFloat64(callLookupGenerate(f, price, priceParams))
        @Assert(priceValue >= 5.0 && priceValue <= 6.0)
        @Assert(testFormatFloat64(testGenerateOf(price)(f, None, price)) >= 0.0)
    }

    @TestCase
    func testLookupIntegers(): Unit {
        let f = Faker(8002)
        let numberInfo = testInfoOf(getFuncLookup("number"))
        let p1 = newMapParams()
        p1.add("min", "5")
        p1.add("max", "9")
        let numberValue = testFormatInt64(callLookupGenerate(f, numberInfo, p1))
        @Assert(numberValue >= 5 && numberValue <= 9)
        let uintn = testInfoOf(getFuncLookup("uintn"))
        let uintValue = testFormatUInt64(callLookupGenerate(f, uintn, testOptionalParams("n", "10")))
        @Assert(uintValue < 10u64)
        let uintrange = testInfoOf(getFuncLookup("uintrange"))
        let urParams = newMapParams()
        urParams.add("min", "5")
        urParams.add("max", "7")
        let urValue = testFormatUInt64(callLookupGenerate(f, uintrange, urParams))
        @Assert(urValue >= 5u64 && urValue <= 7u64)
        let intn = testInfoOf(getFuncLookup("intn"))
        let intValue = testFormatInt64(callLookupGenerate(f, intn, testOptionalParams("n", "10")))
        @Assert(intValue >= 0 && intValue < 10)
        let intrange = testInfoOf(getFuncLookup("intrange"))
        let irParams = newMapParams()
        irParams.add("min", "-3")
        irParams.add("max", "3")
        let irValue = testFormatInt64(callLookupGenerate(f, intrange, irParams))
        @Assert(irValue >= -3 && irValue <= 3)
        let hex = testInfoOf(getFuncLookup("hexuint"))
        let hexValue = testAnyAsString(callLookupGenerate(f, hex, testOptionalParams("bitSize", "16")))
        @Assert(hexValue.startsWith("0x") && hexValue.size == 6)
        let hexDefault = testAnyAsString(callLookupGenerate(f, hex, newMapParams()))
        @Assert(hexDefault.startsWith("0x") && hexDefault.size == 4)
    }

    @TestCase
    func testLookupStringsAndGenerate(): Unit {
        let f = Faker(8003)
        let letterInfo = testInfoOf(getFuncLookup("lettern"))
        let letters = testAnyAsString(callLookupGenerate(f, letterInfo, testOptionalParams("count", "5")))
        @Expect(letters.size, 5)
        let digitInfo = testInfoOf(getFuncLookup("digitn"))
        let digits = testAnyAsString(callLookupGenerate(f, digitInfo, testOptionalParams("count", "4")))
        @Expect(digits.size, 4)
        @Assert(Int64.parse(digits) >= 0)
        let numerify = testInfoOf(getFuncLookup("numerify"))
        let numText = testAnyAsString(callLookupGenerate(f, numerify, testOptionalParams("str", "##x")))
        @Expect(numText.size, 3)
        @Expect(numText[2..3], "x")
        let lexify = testInfoOf(getFuncLookup("lexify"))
        let lexText = testAnyAsString(callLookupGenerate(f, lexify, testOptionalParams("str", "??x")))
        @Expect(lexText.size, 3)
        @Expect(lexText[2..3], "x")
        let generateInfo = testInfoOf(getFuncLookup("generate"))
        let genText = testAnyAsString(callLookupGenerate(f, generateInfo, testOptionalParams("str", "a#?b")))
        @Expect(genText.size, 4)
        @Expect(genText[0..1], "a")
        @Expect(genText[3..4], "b")
        let slugInfo = testInfoOf(getFuncLookup("urlslug"))
        let slug = testAnyAsString(callLookupGenerate(f, slugInfo, testOptionalParams("words", "2")))
        @Assert(slug.size > 0 && !slug.contains(" "))
        let slugFallback = testAnyAsString(callLookupGenerate(f, slugInfo, testOptionalParams("words", "0")))
        @Assert(slugFallback.size > 0)
        let slugDefault = testAnyAsString(testGenerateOf(slugInfo)(f, None, slugInfo))
        @Assert(slugDefault.size > 0)
    }

    @TestCase
    func testLookupCollections(): Unit {
        let f = Faker(8004)
        let shuffleInts = testInfoOf(getFuncLookup("shuffleints"))
        let intParams = newMapParams()
        intParams.add("ints", "3")
        intParams.add("ints", "1")
        intParams.add("ints", "2")
        let shuffled = testFormatIntArray(callLookupGenerate(f, shuffleInts, intParams))
        @Expect(shuffled.size, 3)
        @Assert(shuffled.contains(1) && shuffled.contains(2) && shuffled.contains(3))
        let randomInt = testInfoOf(getFuncLookup("randomint"))
        let intPick = testFormatInt64(callLookupGenerate(f, randomInt, intParams))
        @Assert(intPick == 1 || intPick == 2 || intPick == 3)
        let randomUint = testInfoOf(getFuncLookup("randomuint"))
        let uintParams = newMapParams()
        uintParams.add("uints", "5")
        uintParams.add("uints", "6")
        let uintPick = testFormatUInt64(callLookupGenerate(f, randomUint, uintParams))
        @Assert(uintPick == 5u64 || uintPick == 6u64)
        let shuffleStrings = testInfoOf(getFuncLookup("shufflestrings"))
        let strParams = newMapParams()
        strParams.add("strs", "a")
        strParams.add("strs", "b")
        strParams.add("strs", "c")
        let shuffledStrings = testFormatStringArray(callLookupGenerate(f, shuffleStrings, strParams))
        @Expect(shuffledStrings.size, 3)
        @Assert(shuffledStrings.contains("a") && shuffledStrings.contains("c"))
        let randomString = testInfoOf(getFuncLookup("randomstring"))
        let pickedString = testAnyAsString(callLookupGenerate(f, randomString, strParams))
        @Assert(pickedString == "a" || pickedString == "b" || pickedString == "c")
    }

    @TestCase
    func testLookupTeamsDiceAndWeighted(): Unit {
        let f = Faker(8005)
        let teamsInfo = testInfoOf(getFuncLookup("teams"))
        let teamParams = newMapParams()
        teamParams.add("people", "a")
        teamParams.add("people", "b")
        teamParams.add("people", "c")
        teamParams.add("teams", "x")
        teamParams.add("teams", "y")
        let teams = testFormatTeamMap(callLookupGenerate(f, teamsInfo, teamParams))
        var total = 0
        for (pair in teams) {
            @Assert(pair[0] == "x" || pair[0] == "y")
            total += pair[1].size
        }
        @Expect(total, 3)
        let dice = testInfoOf(getFuncLookup("dice"))
        let diceParams = newMapParams()
        diceParams.add("numdice", "3")
        diceParams.add("sides", "6")
        let rolls = testFormatIntArray(callLookupGenerate(f, dice, diceParams))
        @Expect(rolls.size, 3)
        for (roll in rolls) {
            @Assert(roll >= 1 && roll <= 6)
        }
        let diceDefault = testFormatIntArray(testGenerateOf(dice)(f, None, dice))
        @Expect(diceDefault.size, 1)
        let weighted = testInfoOf(getFuncLookup("weighted"))
        let wParams = newMapParams()
        wParams.add("options", "a")
        wParams.add("options", "b")
        wParams.add("weights", "1")
        wParams.add("weights", "0")
        @Expect(testAnyAsString(callLookupGenerate(f, weighted, wParams)), "a")
    }

    @TestCase
    func testLookupLoremIpsum(): Unit {
        let f = Faker(8006)
        let sentence = testInfoOf(getFuncLookup("loremipsumsentence"))
        let text = testAnyAsString(callLookupGenerate(f, sentence, testOptionalParams("wordcount", "3")))
        @Assert(text.size > 0)
        let paragraph = testInfoOf(getFuncLookup("loremipsumparagraph"))
        let pParams = newMapParams()
        pParams.add("paragraphcount", "2")
        pParams.add("sentencecount", "1")
        pParams.add("wordcount", "2")
        pParams.add("paragraphseparator", "|")
        let body = testAnyAsString(callLookupGenerate(f, paragraph, pParams))
        @Assert(body.contains("|"))
        var thrown = 0
        try {
            callLookupGenerate(f, sentence, testOptionalParams("wordcount", "0"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid word count, must be greater than 0, less than 50")
        }
        try {
            callLookupGenerate(f, sentence, testOptionalParams("wordcount", "51"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid word count, must be greater than 0, less than 50")
        }
        try {
            callLookupGenerate(f, paragraph, testOptionalParams("paragraphcount", "0"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid paragraph count, must be greater than 0, less than 20")
        }
        try {
            callLookupGenerate(f, paragraph, testOptionalParams("paragraphcount", "21"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid paragraph count, must be greater than 0, less than 20")
        }
        @Expect(thrown, 4)
    }

    @TestCase
    func testLookupLoremIpsumMoreErrors(): Unit {
        let f = Faker(8007)
        let paragraph = testInfoOf(getFuncLookup("loremipsumparagraph"))
        var thrown = 0
        let base = newMapParams()
        base.add("paragraphcount", "1")
        base.add("sentencecount", "0")
        try {
            callLookupGenerate(f, paragraph, base)
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid sentence count, must be greater than 0, less than 20")
        }
        let tooMany = newMapParams()
        tooMany.add("paragraphcount", "1")
        tooMany.add("sentencecount", "21")
        try {
            callLookupGenerate(f, paragraph, tooMany)
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid sentence count, must be greater than 0, less than 20")
        }
        let wordZero = newMapParams()
        wordZero.add("paragraphcount", "1")
        wordZero.add("sentencecount", "1")
        wordZero.add("wordcount", "0")
        try {
            callLookupGenerate(f, paragraph, wordZero)
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid word count, must be greater than 0, less than 50")
        }
        let wordMany = newMapParams()
        wordMany.add("paragraphcount", "1")
        wordMany.add("sentencecount", "1")
        wordMany.add("wordcount", "51")
        try {
            callLookupGenerate(f, paragraph, wordMany)
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid word count, must be greater than 0, less than 50")
        }
        @Expect(thrown, 4)
        let generateInfo = testInfoOf(getFuncLookup("generate"))
        let longText = "a" + f.randomStringFrom(["b"], 1000)
        try {
            callLookupGenerate(f, generateInfo, testOptionalParams("str", longText))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "string length is too large. limit to 1000 characters")
        }
        @Expect(thrown, 5)
    }

    @TestCase
    func testLookupSvg(): Unit {
        let f = Faker(8008)
        let svg = testInfoOf(getFuncLookup("svg"))
        let defaultSvg = testAnyAsString(callLookupGenerate(f, svg, newMapParams()))
        @Assert(defaultSvg.startsWith("<svg") && defaultSvg.endsWith("</svg>"))
        @Assert(defaultSvg.contains("width=\"500\""))
        @Expect(svg.params[2].options[0], "rect")
        @Expect(svg.params[2].options.size, 6)
        let customParams = newMapParams()
        customParams.add("width", "100")
        customParams.add("height", "120")
        customParams.add("type", D_HTML_SVG[0])
        customParams.add("colors", "red")
        customParams.add("colors", "blue")
        let custom = testAnyAsString(callLookupGenerate(f, svg, customParams))
        @Assert(custom.contains("width=\"100\"") && custom.contains("height=\"120\""))
        let noneResult = testAnyAsString(testGenerateOf(svg)(f, None, svg))
        @Assert(noneResult.startsWith("<svg"))
        var thrown = 0
        try {
            callLookupGenerate(f, svg, testOptionalParams("width", "5"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid image width, must be greater than 10, less than 1000")
        }
        try {
            callLookupGenerate(f, svg, testOptionalParams("height", "1000"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid image height, must be greater than 10, less than 1000")
        }
        try {
            callLookupGenerate(f, svg, testOptionalParams("type", "nope"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Assert(e.message.startsWith("invalid svg type, must be one of "))
        }
        @Expect(thrown, 3)
    }

    @TestCase
    func testLookupPassword(): Unit {
        let f = Faker(8009)
        let info = testInfoOf(getFuncLookup("password"))
        let text = testAnyAsString(callLookupGenerate(f, info, newMapParams()))
        @Expect(text.size, 12)
        var hasLower = false
        var hasUpper = false
        var hasDigit = false
        var hasSpecial = false
        for (c in text.runes()) {
            let code = UInt32(c)
            if (code >= 97 && code <= 122) {
                hasLower = true
            } else if (code >= 65 && code <= 90) {
                hasUpper = true
            } else if (code >= 48 && code <= 57) {
                hasDigit = true
            } else if ("!@.-_*".toRuneArray().contains(c)) {
                hasSpecial = true
            }
        }
        @Assert(hasLower && hasUpper && hasDigit && hasSpecial)
        let allOff = newMapParams()
        allOff.add("lower", "false")
        allOff.add("upper", "false")
        allOff.add("numeric", "false")
        allOff.add("special", "false")
        allOff.add("space", "false")
        allOff.add("length", "5")
        let fallback = testAnyAsString(callLookupGenerate(f, info, allOff))
        @Expect(fallback.size, 5)
        let short = newMapParams()
        short.add("length", "1")
        @Expect(testAnyAsString(callLookupGenerate(f, info, short)).size, 5)
    }

    @TestCase
    func testLookupPasswordSpaceModes(): Unit {
        let f = Faker(8010)
        let info = testInfoOf(getFuncLookup("password"))
        let spaceOnly = newMapParams()
        spaceOnly.add("lower", "false")
        spaceOnly.add("upper", "false")
        spaceOnly.add("numeric", "false")
        spaceOnly.add("special", "false")
        spaceOnly.add("space", "true")
        spaceOnly.add("length", "10")
        let spaced = testAnyAsString(callLookupGenerate(f, info, spaceOnly))
        @Expect(spaced.size, 10)
        @Assert(!spaced.startsWith(" ") && !spaced.endsWith(" "))
        @Assert(spaced.contains(" "))
        var index = 0
        while (index < 60) {
            let params = newMapParams()
            params.add("lower", "true")
            params.add("upper", "false")
            params.add("numeric", "false")
            params.add("special", "false")
            params.add("space", "true")
            params.add("length", "5")
            let pw = testAnyAsString(callLookupGenerate(Faker(UInt64(8300 + index)), info, params))
            @Expect(pw.size, 5)
            @Assert(!pw.startsWith(" ") && !pw.endsWith(" "))
            index++
        }
    }

    @TestCase
    func testLookupPasswordErrors(): Unit {
        let f = Faker(8011)
        let info = testInfoOf(getFuncLookup("password"))
        var thrown = 0
        try {
            callLookupGenerate(f, info, testOptionalParams("lower", "maybe"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "lower field could not parse to bool value")
        }
        try {
            callLookupGenerate(f, info, testOptionalParams("length", "long"))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "length field could not parse to int value")
        }
        @Expect(thrown, 2)
        let meta = testInfoOf(getFuncLookup("csv"))
        @Expect(meta.params.size, 3)
        @Expect(meta.params[0].defaultValue, ",")
        @Expect(meta.params[1].defaultValue, "100")
        let jsonMeta = testInfoOf(getFuncLookup("json"))
        @Expect(jsonMeta.params[0].defaultValue, "object")
        @Expect(jsonMeta.params[2].defaultValue, "false")
        let xmlMeta = testInfoOf(getFuncLookup("xml"))
        @Expect(xmlMeta.params[0].defaultValue, "single")
        @Expect(xmlMeta.params[1].defaultValue, "xml")
        @Expect(xmlMeta.params[2].defaultValue, "record")
        let sqlMeta = testInfoOf(getFuncLookup("sql"))
        @Expect(sqlMeta.params[1].defaultValue, "100")
        let fwMeta = testInfoOf(getFuncLookup("fixed_width"))
        @Expect(fwMeta.params[0].defaultValue, "10")
    }

    @TestCase
    func testFormatHelpersAndFallbacks(): Unit {
        @Expect(testInfoOf(None).display, "")
        @Expect(testFormatInt64("x"), -1)
        @Expect(testFormatUInt64("x"), 0u64)
        @Expect(testFormatFloat64("x"), -1.0)
        @Expect(Float64(testFormatFloat32("x")), -1.0)
        @Expect(testFormatBool("x"), false)
        @Expect(testFormatBool(true), true)
        @Expect(testFormatStringArray("x").size, 0)
        @Expect(testFormatIntArray("x").size, 0)
        @Expect(testFormatTeamMap("x").size, 0)
        @Expect(lookupForField("firstname").display, "First Name")
        var threw = false
        try {
            lookupForField("nope")
        } catch (e: IllegalArgumentException) {
            threw = true
            @Expect(e.message, "invalid function, nope does not exist")
        }
        @Assert(threw)
        let fields = formatFieldJsonValues(["{\"name\":\"a\",\"function\":\"tfmt_plain\"}", "{\"name\":\"b\",\"function\":\"autoincrement\"}"])
        @Expect(fields.size, 2)
        @Expect(fields[0].name, "a")
        @Expect(fields[1].function, "autoincrement")
        let random = randomFormatFields(Faker(8012))
        @Assert(random.size >= 1 && random.size <= 5)
        @Expect(random[0].name, random[0].function)
    }

    @TestCase
    func testJsonEscapeAndFloatFormat(): Unit {
        @Expect(formatJsonFloat(1.0), "1")
        @Expect(formatJsonFloat(1.5), "1.5")
        @Expect(formatJsonFloat(100.0), "100")
        @Expect(formatJsonFloat(0.0), "0")
        @Expect(formatJsonFloat(-2.25), "-2.25")
        @Expect(jsonEscapeString("a\"b\\c\nd\re\tf"), "\"a\\\"b\\\\c\\nd\\re\\tf\"")
        let ctrl = Rune(UInt32(1)).toString()
        @Expect(jsonEscapeString(ctrl), "\"\\u0001\"")
        let ctrlC = Rune(UInt32(12)).toString()
        @Expect(jsonEscapeString(ctrlC), "\"\\u000c\"")
        @Expect(jsonNodeToString(jsonParse("\"a\\tb\""), false, 0), "\"a\\tb\"")
        @Expect(jsonNodeToString(jsonParse("\"\\/x\""), false, 0), "\"/x\"")
    }

    @TestCase
    func testJsonParseValuesAndNumbers(): Unit {
        @Expect(jsonNodeToString(jsonParse("{\"a\":[1,2,true,false,null,\"x\"]}"), false, 0), "{\"a\":[1,2,true,false,null,\"x\"]}")
        @Expect(jsonNodeToString(jsonParse(" { \"a\" : [ ] } "), false, 0), "{\"a\":[]}")
        @Expect(jsonNodeToString(jsonParse("{}"), false, 0), "{}")
        let nums = "[-12.5e+3,0,-0,1E-2,123]"
        @Expect(jsonNodeToString(jsonParse(nums), false, 0), nums)
        let escaped = jsonNodeToString(jsonParse("\"\\\"\\\\/\\b\\f\\n\\r\\t\\u0041\\u00e9\\uD83D\\uDE00\""), false, 0)
        @Expect(escaped, "\"\\\"\\\\/\\u0008\\u000c\\n\\r\\tA\u{E9}\u{1F600}\"")
        @Expect(jsonNodeToString(jsonParse("\"\\u00e9\""), false, 0), "\"\u{e9}\"")
        let arr = jsonParse("[{\"k\":1},{\"k\":2}]")
        @Expect(jsonNodeToString(arr, true, 0), "[\n    {\n        \"k\": 1\n    },\n    {\n        \"k\": 2\n    }\n]")
    }

    @TestCase
    func testJsonParseInvalid(): Unit {
        let bad = [
            "", "[", "[1", "[1}", "{", "{\"a\"", "{\"a\" 1}", "{\"a\":1]", "{1:2}", "x",
            "truX", "tr", "\"abc", "\"\\", "\"\\q\"", "\"\\u12\"", "\"\\u12G4\"", "\"\\uD800\"",
            "\"\\uD800\\u0041\"", "\"a\nb\"", "-", "1.", "1e", "1e+", "1 2", "[1,]"
        ]
        var thrown = 0
        for (text in bad) {
            try {
                let _ = jsonParse(text)
            } catch (e: IllegalArgumentException) {
                thrown++
            }
        }
        @Expect(thrown, bad.size)
    }

    @TestCase
    func testValueToJsonNodeScalars(): Unit {
        @Expect(jsonNodeToString(valueToJsonNode(JsonNull), false, 0), "null")
        @Expect(jsonNodeToString(valueToJsonNode("x"), false, 0), "\"x\"")
        @Expect(jsonNodeToString(valueToJsonNode(true), false, 0), "true")
        @Expect(jsonNodeToString(valueToJsonNode(Int64(-1)), false, 0), "-1")
        @Expect(jsonNodeToString(valueToJsonNode(Int32(2)), false, 0), "2")
        @Expect(jsonNodeToString(valueToJsonNode(Int16(3)), false, 0), "3")
        @Expect(jsonNodeToString(valueToJsonNode(Int8(4)), false, 0), "4")
        @Expect(jsonNodeToString(valueToJsonNode(UInt64(5)), false, 0), "5")
        @Expect(jsonNodeToString(valueToJsonNode(UInt32(6)), false, 0), "6")
        @Expect(jsonNodeToString(valueToJsonNode(UInt16(7)), false, 0), "7")
        @Expect(jsonNodeToString(valueToJsonNode(UInt8(8)), false, 0), "8")
        @Expect(jsonNodeToString(valueToJsonNode(Float64(1.5)), false, 0), "1.5")
        @Expect(jsonNodeToString(valueToJsonNode(Float32(0.5)), false, 0), "0.5")
        @Expect(jsonNodeToString(valueToJsonNode(r'A'), false, 0), "\"A\"")
        let time: DateTime = Faker(8013).pastDate()
        @Expect(jsonNodeToString(valueToJsonNode(time), false, 0), "\"${time.toString()}\"")
        @Expect(jsonNodeToString(valueToJsonNode(FormatPrintable()), false, 0), "\"printed\"")
        @Expect(jsonNodeToString(valueToJsonNode(FormatPlain()), false, 0), "null")
    }

    @TestCase
    func testValueToJsonNodeCollections(): Unit {
        let strings: Array<String> = ["a", "b"]
        @Expect(jsonNodeToString(valueToJsonNode(strings), false, 0), "[\"a\",\"b\"]")
        let ints: Array<Int64> = [1, 2]
        @Expect(jsonNodeToString(valueToJsonNode(ints), false, 0), "[1,2]")
        let uints: Array<UInt64> = [UInt64(3)]
        @Expect(jsonNodeToString(valueToJsonNode(uints), false, 0), "[3]")
        let floats: Array<Float64> = [1.5, 2.0]
        @Expect(jsonNodeToString(valueToJsonNode(floats), false, 0), "[1.5,2]")
        let bools: Array<Bool> = [true, false]
        @Expect(jsonNodeToString(valueToJsonNode(bools), false, 0), "[true,false]")
        @Expect(jsonNodeToString(valueToJsonNode(formatMapFixture()), false, 0), "{\"a\":\"2\",\"z\":\"1\"}")
        let teams = Faker(8014).teams(["a", "b"], ["x", "y"])
        let teamJson = jsonNodeToString(valueToJsonNode(teams), false, 0)
        @Assert(teamJson.startsWith("{\""))
        let f = Faker(8014)
        @Assert(jsonNodeToString(valueToJsonNode(f.addressInfo()), false, 0).contains("\"address\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.jobInfo()), false, 0).contains("\"company\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.creditCard()), false, 0).contains("\"number\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.contact()), false, 0).contains("\"email\":"))
        let person = jsonNodeToString(valueToJsonNode(f.person()), false, 0)
        @Assert(person.contains("\"first_name\":") && person.contains("\"credit_card\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.book()), false, 0).contains("\"title\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.car()), false, 0).contains("\"brand\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.movie()), false, 0).contains("\"name\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.song()), false, 0).contains("\"artist\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.album()), false, 0).contains("\"label\":"))
        @Assert(jsonNodeToString(valueToJsonNode(f.currency()), false, 0).contains("\"short\":"))
        let product = jsonNodeToString(valueToJsonNode(f.product()), false, 0)
        @Assert(product.contains("\"upc\":") && product.contains("\"categories\":"))
    }

    @TestCase
    func testAnyToPlainStringAndOutput(): Unit {
        @Expect(anyToPlainString("s"), "s")
        @Expect(anyToPlainString(true), "true")
        @Expect(anyToPlainString(false), "false")
        @Expect(anyToPlainString(Int64(-1)), "-1")
        @Expect(anyToPlainString(Int32(2)), "2")
        @Expect(anyToPlainString(Int16(3)), "3")
        @Expect(anyToPlainString(Int8(4)), "4")
        @Expect(anyToPlainString(UInt64(5)), "5")
        @Expect(anyToPlainString(UInt32(6)), "6")
        @Expect(anyToPlainString(UInt16(7)), "7")
        @Expect(anyToPlainString(UInt8(8)), "8")
        @Expect(anyToPlainString(Float64(1.5)), "1.5")
        @Expect(anyToPlainString(Float32(0.5)), "0.5")
        let time: DateTime = Faker(8015).pastDate()
        @Expect(anyToPlainString(time), time.toString())
        @Expect(anyToPlainString(formatMapFixture()), "{\"a\":\"2\",\"z\":\"1\"}")
        @Expect(jsonNodeToString(valueToOutputJsonNode("{\"a\": 1}", "[]byte"), false, 0), "{\"a\":1}")
        @Expect(jsonNodeToString(valueToOutputJsonNode("x", "string"), false, 0), "\"x\"")
        @Expect(jsonNodeToString(valueToOutputJsonNode(Int64(5), "int"), false, 0), "5")
    }

    @TestCase
    func testParseFieldJson(): Unit {
        let field = parseFieldJson("{\"name\":\"rec\",\"function\":\"json\",\"params\":{\"s\":\"x\",\"n\":42,\"b\":true,\"arr\":[\"p\",\"q\"],\"obj\":{\"k\":1,\"z\":[2]},\"nul\":null}}")
        @Expect(field.name, "rec")
        @Expect(field.function, "json")
        @Expect(field.params.size(), 5)
        @Expect(field.params.get("s")[0], "x")
        @Expect(field.params.get("n")[0], "42")
        @Expect(field.params.get("b")[0], "true")
        @Expect(field.params.get("arr").size, 2)
        @Expect(field.params.get("arr")[1], "q")
        @Expect(field.params.get("obj")[0], "{\"k\":1,\"z\":[2]}")
        let nonString = parseFieldJson("{\"name\":7,\"function\":false}")
        @Expect(nonString.name, "")
        @Expect(nonString.function, "")
        let nullParams = parseFieldJson("{\"name\":\"a\",\"function\":\"b\",\"params\":null}")
        @Expect(nullParams.params.size(), 0)
        let plain = parseFieldJson("{\"other\":\"x\"}")
        @Expect(plain.name, "")
        var thrown = 0
        try {
            parseFieldJson("[]")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid field json")
        }
        try {
            parseFieldJson("{\"params\":[1]}")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "invalid field params")
        }
        @Expect(thrown, 2)
    }
}
