package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.ArrayList
import std.collection.HashMap
import std.time.DateTime
import std.time.TimeZone
import std.unittest.*
import std.unittest.testmacro.*
import gofakeit4cj.macros.*

@FakeFill
public class TestInner {
    @FakeField["{firstname}"] public var label: String = ""
    public var count: Int64 = 0

    public init() {}
}

@FakeFill
public class TestNode {
    public var value: String = ""
    public var next: ?TestNode = None
    @FakeSize["1"] public var children: Array<TestNode> = []

    public init() {}
}

public class TestFakeableValue <: Fakeable {
    public var label: String = ""

    public init(label!: String = "") {
        this.label = label
    }

    public func fake(faker: Faker): Any {
        return TestFakeableValue(label: "fake-${faker.number(1, 9)}")
    }
}

public class TestWrongFake <: Fakeable {
    public init() {}

    public func fake(faker: Faker): Any {
        return faker.name()
    }
}

public class TestBadValue {
    public var label: String = ""

    public init() {}
}

public class TestManualFill <: FakeFillable {
    public var name: String = ""

    public init() {}

    public func fakeFill(faker: Faker, depth: Int64): Unit {
        if (depth >= faker.recursiveDepth) {
            return
        }
        this.name = faker.firstName()
    }
}

public class TestLookupItem {
    public var label: String = ""

    public init(label!: String = "") {
        this.label = label
    }
}

@FakeFill
public class TestTagged {
    @FakeField["{t_test_item}"] public var item: TestLookupItem = TestLookupItem()
    @FakeField["{t_test_item}"] public var maybe: ?TestLookupItem = None
    @FakeField["{t_test_str:hello}"] public var textParam: TestLookupItem = TestLookupItem()
    @FakeField["{t_test_pair:7,[3,4]}"] public var multiParam: TestLookupItem = TestLookupItem()

    public init() {}
}

@FakeFill
public class TestBrokenTag {
    @FakeField["{t_test_pair:7,[3}"] public var item: TestLookupItem = TestLookupItem()

    public init() {}
}

@FakeFill
public class TestFakeableHolder {
    public var custom: TestFakeableValue = TestFakeableValue()

    public init() {}
}

@FakeFill
public class TestWrongFakeHolder {
    public var custom: TestWrongFake = TestWrongFake()

    public init() {}
}

@FakeFill
public class TestDateTimeHolder {
    public var plain: DateTime = DateTime.now()
    @FakeField["{date}"] public var tagged: DateTime = DateTime.now()
    @FakeField["{number:1900,1950}-12-05"] @FakeFormat["2006-01-02"] public var goFormat: DateTime = DateTime.now()
    @FakeField["{number:1900,1950}-12-05"] @FakeFormat["yyyy-MM-dd"] public var javaFormat: DateTime = DateTime.now()
    @FakeField["{daterange:1970-01-01,2000-12-31,2006-01-02}"] @FakeFormat["yyyy-MM-dd"] public var ranged: DateTime = DateTime.now()
    public var maybe: ?DateTime = None
    @FakeField["{t_time_fixed}"] public var custom: DateTime = DateTime.now()
    @FakeField["{t_time_fixed}"] public var maybeTagged: ?DateTime = None
    @FakeSize["2"] @FakeField["{date}"] public var dates: Array<DateTime> = []
    @FakeSize["2"] @FakeField["{number:2000,2005}-03-04"] @FakeFormat["yyyy-MM-dd"] public var list: ArrayList<DateTime> = ArrayList<DateTime>()
    @FakeSize["2"] public var map: HashMap<String, DateTime> = HashMap<String, DateTime>()
    @FakeField["{t_time_unpadded}"] @FakeFormat["2006-01-02"] public var unpadded: DateTime = DateTime.now()
    @FakeField["{t_time_trailing}"] @FakeFormat["2006-01-02"] public var trimmed: DateTime = DateTime.now()
    @FakeField["{t_time_monotonic}"] @FakeFormat["2006-01-02 15:04:05"] public var monotonic: DateTime = DateTime.now()
    @FakeField["{t_time_dupzone}"] public var dupZone: DateTime = DateTime.now()
    @FakeField["{t_time_zoned}"] @FakeFormat["2006-01-02T15:04:05Z07:00"] public var zoned: DateTime = DateTime.now()

    public init() {}
}

@FakeFill
public class TestPerson {
    @FakeField["{firstname}"] public var name: String = ""
    public var plain: String = ""
    @FakeField["skip"] public var skipped: String = "stay"
    @FakeField["-"] public var skippedAlt: String = "stay2"
    @FakeField["123"] public var constInt: Int16 = 0
    @FakeField["{number:1,10}"] public var ranged: Int64 = 0
    public var age: Int64 = 0
    public var smallSigned: Int8 = 0
    public var medium: Int32 = 0
    public var smallUnsigned: UInt8 = 0
    public var unsigned16: UInt16 = 0
    public var unsigned32: UInt32 = 0
    public var unsigned64: UInt64 = 0
    @FakeField["-128"] public var fixed8: Int8 = 0
    @FakeField["-32768"] public var fixed16: Int16 = 0
    @FakeField["-2147483648"] public var fixed32: Int32 = 0
    @FakeField["-9223372036854775808"] public var fixed64: Int64 = 0
    @FakeField["255"] public var fixedU8: UInt8 = 0
    @FakeField["65535"] public var fixedU16: UInt16 = 0
    @FakeField["4294967295"] public var fixedU32: UInt32 = 0
    @FakeField["18446744073709551615"] public var fixedU64: UInt64 = 0
    @FakeField["123.5"] public var score: Float32 = 0.0
    @FakeField["{latitude}"] public var lat: Float64 = 0.0
    public var freeScore: Float32 = 0.0
    public var freeLat: Float64 = 0.0
    @FakeField["true"] public var flag: Bool = false
    public var freeFlag: Bool = false
    @FakeField["{firstname}"] @FakeSize["3"] public var names: Array<String> = []
    @FakeSize["2,4"] public var counts: Array<Int64> = []
    public var nested: Array<Array<String>> = []
    @FakeSize["2"] public var list: ArrayList<String> = ArrayList<String>()
    @FakeSize["3"] public var map: HashMap<String, Int64> = HashMap<String, Int64>()
    @FakeSize["2"] public var innerList: ArrayList<TestInner> = ArrayList<TestInner>()
    @FakeSize["2"] public var innerMap: HashMap<String, TestInner> = HashMap<String, TestInner>()
    public var inner: TestInner = TestInner()
    public var maybe: ?TestInner = None
    @FakeField["{firstname}"] public var maybeName: ?String = None
    public var maybeCount: ?Int64 = None
    public var maybeFlag: ?Bool = None
    @FakeSize["2"] public var people: Array<TestInner> = []
    public var custom: TestFakeableValue = TestFakeableValue()
    public var pair: HashMap<Int64, String> = HashMap<Int64, String>()

    public init() {}
}

@Test
class StructFakeTest {
    @TestCase
    func testStructFillAllFieldTypes(): Unit {
        let f = Faker(9501)
        let p = f.structFill(TestPerson())
        @Expect(p.name.size > 0, true)
        @Assert(p.plain.size >= 4 && p.plain.size <= 10)
        @Expect(p.plain.contains("?"), false)
        @Expect(p.skipped, "stay")
        @Expect(p.skippedAlt, "stay2")
        @Expect(p.constInt, 123)
        @Assert(p.ranged >= 1 && p.ranged <= 10)
        @Expect(p.fixed8, Int8(-128))
        @Expect(p.fixed16, Int16(-32768))
        @Expect(p.fixed32, Int32(-2147483648))
        @Expect(p.fixed64, Int64.Min)
        @Expect(p.fixedU8, 255u8)
        @Expect(p.fixedU16, 65535u16)
        @Expect(p.fixedU32, 4294967295u32)
        @Expect(p.fixedU64, UInt64.Max)
        @Expect(p.score, Float32(123.5))
        @Assert(p.freeScore >= 0.0 && p.freeScore < 1.0)
        @Assert(p.freeLat >= 0.0 && p.freeLat < 1.0)
        @Expect(p.flag, true)
        @Expect(p.names.size, 3)
        for (item in p.names) {
            @Expect(item.size > 0, true)
        }
        @Assert(p.counts.size >= 2 && p.counts.size <= 4)
        @Assert(p.nested.size >= 1 && p.nested.size <= 10)
        for (row in p.nested) {
            @Assert(row.size >= 1 && row.size <= 10)
        }
        @Expect(p.list.size, 2)
        @Expect(p.list[0].size > 0, true)
        @Expect(p.map.size, 3)
        @Expect(p.innerList.size, 2)
        @Expect(p.innerList[0].label.size > 0, true)
        @Expect(p.innerMap.size, 2)
        @Expect(p.inner.label.size > 0, true)
        @Expect(p.maybe.isSome(), true)
        @Expect(p.maybeName.isSome(), true)
        @Expect(p.maybeCount.isSome(), true)
        @Expect(p.maybeFlag.isSome(), true)
        @Expect(p.people.size, 2)
        @Expect(p.people[0].label.size > 0, true)
        @Assert(p.custom.label.startsWith("fake-"))
        @Expect(p.pair.size >= 1 && p.pair.size <= 10, true)
        let again = Faker(9501).structFill(TestPerson())
        @Expect(p.name, again.name)
        @Expect(p.age, again.age)
        @Expect(p.innerMap.size, again.innerMap.size)
        @Expect(p.map.size, again.map.size)
        let zero = Faker(9502)
        zero.recursiveDepth = 0
        let empty = zero.structFill(TestPerson())
        @Expect(empty.name, "")
        @Expect(empty.inner.label, "")
        @Expect(empty.maybe.isNone(), true)
        @Expect(empty.people.size, 0)
        @Expect(empty.names.size, 0)
        let one = Faker(9503)
        one.recursiveDepth = 1
        let shallow = one.structFill(TestPerson())
        @Expect(shallow.name.size > 0, true)
        @Expect(shallow.inner.label, "")
        @Expect(shallow.maybe.isNone(), true)
        @Expect(shallow.maybeName.isSome(), true)
    }

    @TestCase
    func testRecursiveAndCustomFill(): Unit {
        let f = Faker(9504)
        let node = f.structFill(TestNode())
        @Expect(node.value.size > 0, true)
        @Expect(node.next.isSome(), true)
        var depth = 0
        var cur: ?TestNode = node.next
        while (cur.isSome() && depth < 20) {
            match (cur) {
                case Some(n) =>
                    depth++
                    cur = n.next
                case None => ()
            }
        }
        @Assert(depth <= 10)
        let limited = Faker(9505)
        limited.recursiveDepth = 2
        let small = limited.structFill(TestNode())
        @Expect(small.value.size > 0, true)
        @Expect(small.next.isSome(), true)
        let second = testUnwrap<TestNode>(small.next, TestNode())
        @Expect(second.value.size > 0, true)
        @Expect(second.next.isNone(), true)
        let manual = TestManualFill()
        let filledManual = Faker(9506).structFill(manual)
        @Expect(filledManual.name.size > 0, true)
        let zeroDepth = Faker(95060)
        zeroDepth.recursiveDepth = 0
        let shallowManual = zeroDepth.structFill(TestManualFill())
        @Expect(shallowManual.name, "")
        let fakeable = Faker(9507).structFill(TestFakeableValue(label: "old"))
        @Assert(fakeable.label.startsWith("fake-"))
        let holder = Faker(9508).structFill(TestFakeableHolder())
        @Assert(holder.custom.label.startsWith("fake-"))
        let wrong = testError({ => Faker(9509).structFill(TestWrongFakeHolder()) })
        @Expect(wrong.contains("does not match"), true)
        let missing = testError({ => Faker(9510).structFill(TestBadValue()) })
        @Expect(missing.contains("cannot populate value"), true)
    }

    @TestCase
    func testTaggedLookupFields(): Unit {
        registerStructFakeTestLookups()
        try {
            let f = Faker(9511)
            let tagged = f.structFill(TestTagged())
            @Expect(tagged.item.label, "static-item")
            @Expect(tagged.maybe.isSome(), true)
            let maybeValue = testUnwrap<TestLookupItem>(tagged.maybe, TestLookupItem())
            @Expect(maybeValue.label, "static-item")
            @Expect(tagged.textParam.label, "hello")
            @Expect(tagged.multiParam.label, "7:2")
            let broken = testError({ => Faker(9512).structFill(TestBrokenTag()) })
            @Expect(broken.contains("missing ending ]"), true)
            let shallowFaker = Faker(9513)
            shallowFaker.recursiveDepth = 1
            let shallow = shallowFaker.structFill(TestTagged())
            @Expect(shallow.item.label, "")
            @Expect(shallow.maybe.isNone(), true)
            @Expect(fakeTaggedValue<TestLookupItem>(Faker(9514), TestLookupItem(label: "keep"), "{t_test_item}", 20).label, "keep")
            @Expect(fakeFillOptionalTaggedValue<TestLookupItem>(Faker(9514), None, "{t_test_item}", 20).isNone(), true)
            let oldValue = testUnwrap<TestLookupItem>(fakeFillOptionalTaggedValue<TestLookupItem>(Faker(9514), Some(TestLookupItem(label: "old")), "{t_test_item}", 20), TestLookupItem())
            @Expect(oldValue.label, "old")
            let castError = testError({ => fakeLookupValueAs<TestLookupItem>(Faker(9515), "{t_test_str_plain:abc}") })
            @Expect(castError.contains("does not match"), true)
            let missingLookup = testError({ => fakeLookupValueAs<TestLookupItem>(Faker(9516), "{t_missing_lookup}") })
            @Expect(missingLookup.contains("not found"), true)
            let noGen = testError({ => fakeLookupValueAs<TestLookupItem>(Faker(9517), "{t_test_nogen}") })
            @Expect(noGen.contains("has no generator"), true)
        } finally {
            removeFuncLookup("t_test_item")
            removeFuncLookup("t_test_str")
            removeFuncLookup("t_test_str_plain")
            removeFuncLookup("t_test_pair")
            removeFuncLookup("t_test_nogen")
        }
    }

    @TestCase
    func testTagHelpers(): Unit {
        let f = Faker(9518)
        @Assert(fakeTagString(f, "").size >= 4)
        @Expect(fakeTagString(f, "ABC"), "ABC")
        @Expect(fakeTagString(f, "{firstname}").size > 0, true)
        @Expect(fakeTagInt8(Faker(9518), ""), Faker(9518).int8())
        @Expect(fakeTagInt16(Faker(9518), ""), Faker(9518).int16())
        @Expect(fakeTagInt32(Faker(9518), ""), Faker(9518).int32())
        @Expect(fakeTagInt64(Faker(9518), ""), Faker(9518).int64())
        @Expect(fakeTagUInt8(Faker(9518), ""), Faker(9518).uint8())
        @Expect(fakeTagUInt16(Faker(9518), ""), Faker(9518).uint16())
        @Expect(fakeTagUInt32(Faker(9518), ""), Faker(9518).uint32())
        @Expect(fakeTagUInt64(Faker(9518), ""), Faker(9518).uint64())
        @Expect(fakeTagFloat32(Faker(9518), ""), Faker(9518).float32())
        @Expect(fakeTagFloat64(Faker(9518), ""), Faker(9518).float64())
        @Expect(fakeTagBool(Faker(9518), ""), Faker(9518).bool())
        @Expect(fakeTagInt8(Faker(9518), "-12"), Int8(-12))
        @Expect(fakeTagInt16(Faker(9518), "-1234"), Int16(-1234))
        @Expect(fakeTagInt32(Faker(9518), "-123456"), Int32(-123456))
        @Expect(fakeTagInt64(Faker(9518), "-123456789012"), Int64(-123456789012))
        @Expect(fakeTagUInt8(Faker(9518), "200"), 200u8)
        @Expect(fakeTagUInt16(Faker(9518), "60000"), 60000u16)
        @Expect(fakeTagUInt32(Faker(9518), "4000000000"), 4000000000u32)
        @Expect(fakeTagUInt64(Faker(9518), "18000000000000000000"), 18000000000000000000u64)
        @Expect(fakeTagFloat32(Faker(9518), "1.5"), Float32(1.5))
        @Expect(fakeTagFloat64(Faker(9518), "2.5"), 2.5)
        @Expect(fakeTagBool(Faker(9518), "1"), true)
        @Expect(fakeTagBool(Faker(9518), "f"), false)
        @Expect(fakeTagBool(Faker(9518), "True"), true)
        @Expect(fakeTagBool(Faker(9518), "FALSE"), false)
        let badTags: Array<(String, String)> = [
            ("int8", "128"), ("int8s", "x"), ("int16", "32768"), ("int32", "2147483648"),
            ("int64", "9223372036854775808"), ("uint8", "256"), ("uint8n", "-1"),
            ("uint16", "65536"), ("uint32", "4294967296"), ("uint64", "18446744073709551616"),
            ("float32", "1e39"), ("float32s", "x"), ("float64", "1e400"), ("float64s", "x"),
            ("bool", "maybe")
        ]
        for (item in badTags) {
            let message = testError({ => testBadTag(f, item[0], item[1]) })
            @Expect(message.size > 0, true)
        }
    }

    @TestCase
    func testSizeAndSplitHelpers(): Unit {
        let f = Faker(9519)
        @Expect(fakeParseSize(f, "3"), 3)
        @Expect(fakeParseSize(f, " 4 "), 4)
        let ranged = fakeParseSize(f, "2, 5")
        @Assert(ranged >= 2 && ranged <= 5)
        let defaultSize = fakeSizeFromTag(f, "", 0)
        @Expect(defaultSize >= 1 && defaultSize <= 10, true)
        @Expect(fakeSizeFromTag(f, "", 7), 7)
        @Expect(fakeSizeFromTag(f, "3", 7), 3)
        @Expect(fakeSizeFromTag(f, "9", 7), 7)
        @Expect(fakeSizeFromTag(f, "0", 0), 0)
        @Expect(fakeSizeFromTag(f, "4", 0), 4)
        @Expect(fakeMapSizeFromTag(f, "") >= 1, true)
        @Expect(fakeMapSizeFromTag(f, "5"), 5)
        let badSizes = ["-1", "1,2,3", "a,2", "1,b", "-1,2", "3,2", "1,"]
        for (tag in badSizes) {
            let message = testError({ => fakeParseSize(f, tag) })
            @Expect(message.contains("invalid fakesize"), true)
        }
        let split = fakeLookupSplit("2, [6,20]")
        @Expect(split.size, 2)
        @Expect(split[0], "2")
        @Expect(split[1], "[6,20]")
        let split2 = fakeLookupSplit("[1,2] , 3")
        @Expect(split2.size, 2)
        @Expect(split2[0], "[1,2]")
        @Expect(split2[1], "3")
        let split3 = fakeLookupSplit("[a]")
        @Expect(split3.size, 1)
        @Expect(split3[0], "[a]")
        let split4 = fakeLookupSplit("a,b")
        @Expect(split4.size, 2)
        @Expect(split4[1], "b")
        @Expect(fakeLookupSplit("   ").size, 0)
        let splitError = testError({ => fakeLookupSplit("[1,2") })
        @Expect(splitError.contains("missing ending ]"), true)
        @Expect(fakeTrimSquareBrackets("[[x]]"), "x")
        @Expect(fakeTrimSpaces(" \t a \n"), "a")
        let (name1, params1) = fakeParseNameAndParams("plain")
        @Expect(name1, "plain")
        @Expect(params1, "")
        let (name2, params2) = fakeParseNameAndParams("{{pair:1,2}}")
        @Expect(name2, "pair")
        @Expect(params2, "1,2")
        @Expect(fakeParseMapParams(Info(), "abc").isNone(), true)
        let stringInfo = Info(params: [Param(field: "s", paramType: "string")])
        let stringParams = fakeParseMapParams(stringInfo, "raw text")
        let stringMap = testUnwrap<MapParams>(stringParams, newMapParams())
        @Expect(stringMap.get("s")[0], "raw text")
        let multiInfo = Info(params: [Param(field: "a", paramType: "int"), Param(field: "b", paramType: "[]int")])
        let multiParams = fakeParseMapParams(multiInfo, "5,[7,8],ignored")
        let multiMap = testUnwrap<MapParams>(multiParams, newMapParams())
        @Expect(multiMap.get("a")[0], "5")
        @Expect(multiMap.get("b").size, 2)
        @Expect(multiMap.get("b")[1], "8")
        @Expect(fakeParseMapParams(multiInfo, "[9]").isSome(), true)
        @Expect(fakeParseMapParams(Info(params: [Param(field: "a", paramType: "int")]), "").isNone(), true)
        let arr = fakeBuildArray<Int64>(3, { => 7 })
        @Expect(arr.size, 3)
        @Expect(arr[2], 7)
        @Expect(fakeBuildArray<Int64>(0, { => 7 }).size, 0)
        let list = fakeBuildList<String>(2, { => "x" })
        @Expect(list.size, 2)
        @Expect(list[0], "x")
        let map = fakeBuildMap<Int64, String>(2, { => 1 }, { => "v" })
        @Expect(map.size, 1)
        let mapValue = testUnwrap<String>(map.get(1), "")
        @Expect(mapValue, "v")
        @Expect(fakeBuildMap<Int64, String>(0, { => 1 }, { => "v" }).size, 0)
    }

    @TestCase
    func testFillValueAndErrors(): Unit {
        @Expect(FakeField("{firstname}").value, "{firstname}")
        @Expect(FakeSize("3").value, "3")
        @Expect(testUnwrap<Int64>(Some(8), 5), 8)
        @Expect(testUnwrap<Int64>(None, 5), 5)
        @Expect(testError({ => 7 }), "")
        @Expect(fakeParseSize(Faker(9520), "0"), 0)
        @Expect(fakeParseSize(Faker(9520), "2,2"), 2)
        let f = Faker(9520)
        let inner = TestInner()
        let untouch = fakeFillValue<TestInner>(f, inner, 20)
        @Expect(untouch.label, "")
        let filled = fakeFillValue<TestInner>(f, TestInner(), 1)
        @Expect(filled.label.size > 0, true)
        let manual = fakeFillValue<TestManualFill>(f, TestManualFill(), 1)
        @Expect(manual.name.size > 0, true)
        let fakeable = fakeFillValue<TestFakeableValue>(f, TestFakeableValue(), 1)
        @Assert(fakeable.label.startsWith("fake-"))
        let error = testError({ => fakeFillValue<TestBadValue>(f, TestBadValue(), 0) })
        @Expect(error.contains("FakeFillable or Fakeable"), true)
        let castError = testError({ => fakeAnyAs<TestInner>(UInt8(1)) })
        @Expect(castError.contains("does not match"), true)
        let depthError = testError({ => fakeFillValue<TestWrongFake>(f, TestWrongFake(), 0) })
        @Expect(depthError.contains("does not match"), true)
        let optNone = fakeFillOptionalValue<TestInner>(f, None, { => TestInner() }, 1)
        @Expect(optNone.isSome(), true)
        let optSome = fakeFillOptionalValue<TestInner>(f, Some(TestInner()), { => TestInner() }, 1)
        @Expect(optSome.isSome(), true)
        let optDeep = fakeFillOptionalValue<TestInner>(f, None, { => TestInner() }, 20)
        @Expect(optDeep.isNone(), true)
        let optDeepSome = fakeFillOptionalValue<TestInner>(f, Some(TestInner()), { => TestInner() }, 20)
        @Expect(optDeepSome.isSome(), true)
    }

    @TestCase
    func testDateTimeFields(): Unit {
        registerStructFakeTestLookups()
        let f = Faker(9530)
        let holder = f.structFill(TestDateTimeHolder())
        @Assert(holder.plain.year >= 1970 && holder.plain.year <= 2037)
        @Assert(holder.tagged.hour >= 0 && holder.tagged.hour <= 23)
        @Expect(holder.tagged.year >= 1970, true)
        @Assert(holder.goFormat.year >= 1900 && holder.goFormat.year <= 1950)
        @Expect(holder.goFormat.month.toInteger(), 12)
        @Expect(holder.goFormat.dayOfMonth, 5)
        @Expect(holder.goFormat.hour, 0)
        @Assert(holder.javaFormat.year >= 1900 && holder.javaFormat.year <= 1950)
        @Expect(holder.javaFormat.month.toInteger(), 12)
        @Expect(holder.javaFormat.dayOfMonth, 5)
        @Assert(holder.ranged.year >= 1970 && holder.ranged.year <= 2000)
        @Expect(holder.maybe.isSome(), true)
        @Expect(holder.maybeTagged.isSome(), true)
        let expectedFixed = DateTime.of(year: 2021, month: 11, dayOfMonth: 26, hour: 15, minute: 22, second: 0, timeZone: TimeZone.UTC)
        @Expect(holder.custom.toUnixTimeStamp().toSeconds(), expectedFixed.toUnixTimeStamp().toSeconds())
        let maybeFixed = testUnwrap<DateTime>(holder.maybeTagged, DateTime.now())
        @Expect(maybeFixed.toUnixTimeStamp().toSeconds(), expectedFixed.toUnixTimeStamp().toSeconds())
        @Expect(holder.dates.size, 2)
        for (item in holder.dates) {
            @Assert(item.year >= 1970 && item.year <= 2037)
        }
        @Expect(holder.list.size, 2)
        for (item in holder.list) {
            @Assert(item.year >= 2000 && item.year <= 2005)
            @Expect(item.month.toInteger(), 3)
            @Expect(item.dayOfMonth, 4)
        }
        @Expect(holder.map.size, 2)
        for (pair in holder.map) {
            @Assert(pair[1].year >= 1970 && pair[1].year <= 2037)
        }
        @Expect(holder.unpadded.year, 2021)
        @Expect(holder.unpadded.month.toInteger(), 3)
        @Expect(holder.unpadded.dayOfMonth, 4)
        @Expect(holder.trimmed.year, 2021)
        @Expect(holder.trimmed.month.toInteger(), 3)
        @Expect(holder.trimmed.dayOfMonth, 4)
        @Expect(holder.monotonic.year, 2021)
        @Expect(holder.monotonic.hour, 15)
        @Expect(holder.monotonic.minute, 22)
        @Expect(holder.dupZone.year, 2021)
        @Expect(holder.dupZone.hour, 15)
        @Expect(holder.dupZone.minute, 22)
        let expectedZone = DateTime.of(year: 2021, month: 11, dayOfMonth: 26, hour: 9, minute: 37, second: 0, timeZone: TimeZone.UTC)
        @Expect(holder.dupZone.toUnixTimeStamp().toSeconds(), expectedZone.toUnixTimeStamp().toSeconds())
        @Expect(holder.zoned.year, 2021)
        @Expect(holder.zoned.hour, 15)
        @Expect(holder.zoned.minute, 22)
        let expectedZoned = DateTime.of(year: 2021, month: 11, dayOfMonth: 26, hour: 9, minute: 52, second: 0, timeZone: TimeZone.UTC)
        @Expect(holder.zoned.toUnixTimeStamp().toSeconds(), expectedZoned.toUnixTimeStamp().toSeconds())
        let again = Faker(9530).structFill(TestDateTimeHolder())
        @Expect(again.plain.toUnixTimeStamp().toSeconds(), holder.plain.toUnixTimeStamp().toSeconds())
        @Expect(again.unpadded.toUnixTimeStamp().toSeconds(), holder.unpadded.toUnixTimeStamp().toSeconds())
        @Expect(again.dates.size, holder.dates.size)
        @Expect(again.dates[0].toUnixTimeStamp().toSeconds(), holder.dates[0].toUnixTimeStamp().toSeconds())
    }

    @TestCase
    func testDateTimeHelpers(): Unit {
        registerStructFakeTestLookups()
        @Expect(FakeFormat("2006-01-02").value, "2006-01-02")
        let zero = fakeDateTimeFromLayout(LayoutDateTime(year: 2024, month: 3, day: 5, hour: 6, minute: 7, second: 8, nano: 9))
        @Expect(zero.year, 2024)
        @Expect(zero.nanosecond, 9)
        @Expect(zero.toString().endsWith("Z"), true)
        let offset = fakeDateTimeFromLayout(LayoutDateTime(year: 2024, month: 3, day: 5, hour: 6, minute: 7, second: 8, nano: 9, offset: 19800))
        @Expect(offset.hour, 6)
        @Expect(offset.toString().contains("+05:30"), true)
        @Expect(fakeUnpaddedLayout("2006-01-02"), Some("2006-1-2"))
        @Expect(fakeUnpaddedLayout("2006-1-2").isNone(), true)
        @Expect(fakeUnpaddedLayout("2006-09").isNone(), true)
        @Expect(fakeUnpaddedLayout("20060102").isNone(), true)
        @Expect(fakeUnpaddedLayout("0102").isNone(), true)
        @Expect(fakeUnpaddedLayout("2006-0").isNone(), true)
        let tail = "0".toArray()
        @Expect(fakeSeparatedZeroPad(tail, 0), false)
        let letter = "x1".toArray()
        @Expect(fakeSeparatedZeroPad(letter, 0), false)
        let zeroNext = "00".toArray()
        @Expect(fakeSeparatedZeroPad(zeroNext, 0), false)
        let bigNext = "06".toArray()
        @Expect(fakeSeparatedZeroPad(bigNext, 0), false)
        let gluedPrev = "001".toArray()
        @Expect(fakeSeparatedZeroPad(gluedPrev, 1), false)
        let gluedNext = "0102".toArray()
        @Expect(fakeSeparatedZeroPad(gluedNext, 0), false)
        let exact = testUnwrap<LayoutDateTime>(fakeParseStructDateTime("2006-01-02", "2021-03-04"), LayoutDateTime(year: -1))
        @Expect(exact.year, 2021)
        let short = testUnwrap<LayoutDateTime>(fakeParseStructDateTime("2006-01-02", "2021-3-4"), LayoutDateTime(year: -1))
        @Expect(short.month, 3)
        @Expect(short.day, 4)
        let prefix = testUnwrap<LayoutDateTime>(fakeParseStructDateTime("2006-01-02", "2021-03-04T12:00"), LayoutDateTime(year: -1))
        @Expect(prefix.year, 2021)
        let literalLayout = testUnwrap<LayoutDateTime>(fakeParseStructDateTime("2006-1-2", "2021-3-4xyz"), LayoutDateTime(year: -1))
        @Expect(literalLayout.day, 4)
        @Expect(fakeParseStructDateTime("2006-01-02", "2021-3-4-extra").isNone(), true)
        @Expect(fakeParseStructDateTime("2006-1-2", "bad-value-extra").isNone(), true)
        @Expect(fakeParseStructDateTime("2006-01-02", "bad").isNone(), true)
        let dup = fakeTrimDuplicateZone("2021-11-26 15:22:00 +0545 +0545")
        @Expect(dup[0], "2021-11-26 15:22:00 +0545")
        @Expect(dup[1], "2006-01-02 15:04:05.999999999 -0700")
        let shortText = fakeTrimDuplicateZone("abc")
        @Expect(shortText[0], "abc")
        @Expect(shortText[1], "2006-01-02 15:04:05.999999999 -0700 MST")
        let normalText = fakeTrimDuplicateZone("2021-11-26 15:22:00 +0000 UTC")
        @Expect(normalText[0], "2021-11-26 15:22:00 +0000 UTC")
        @Expect(normalText[1], "2006-01-02 15:04:05.999999999 -0700 MST")
        let a = fakeTagDateTime(Faker(9540), "", "")
        let b = fakeTagDateTime(Faker(9540), "", "")
        @Expect(a.toUnixTimeStamp().toSeconds(), b.toUnixTimeStamp().toSeconds())
        @Expect(a.nanosecond, b.nanosecond)
        let javaTime = fakeTagDateTime(Faker(9541), "{number:1900,1950}-12-05", "yyyy-MM-dd")
        @Assert(javaTime.year >= 1900 && javaTime.year <= 1950)
        @Expect(javaTime.month.toInteger(), 12)
        @Expect(javaTime.dayOfMonth, 5)
        let parseError = testError({ => fakeTagDateTime(Faker(9542), "{t_time_bad}", "") })
        @Expect(parseError.contains("cannot parse date"), true)
    }

    @TestCase
    func testSliceFillOverloads(): Unit {
        let f = Faker(9521)
        let s0 = f.sliceFill(Array<String>())
        @Assert(s0.size >= 1 && s0.size <= 10)
        @Expect(s0[0].size > 0, true)
        let s1 = f.sliceFill(Array<String>(2, repeat: ""))
        @Expect(s1.size, 2)
        let dt0 = f.sliceFill(Array<DateTime>())
        @Assert(dt0.size >= 1 && dt0.size <= 10)
        @Assert(dt0[0].year >= 1970 && dt0[0].year <= 2037)
        let dt1 = Faker(9523).sliceFill(Array<DateTime>(2, repeat: DateTime.now()))
        let dt2 = Faker(9523).sliceFill(Array<DateTime>(2, repeat: DateTime.now()))
        @Expect(dt1.size, 2)
        @Expect(dt1[0].toUnixTimeStamp().toSeconds(), dt2[0].toUnixTimeStamp().toSeconds())
        @Expect(f.sliceFill(Array<Int8>()).size >= 1, true)
        @Expect(f.sliceFill(Array<Int16>()).size >= 1, true)
        @Expect(f.sliceFill(Array<Int32>()).size >= 1, true)
        @Expect(f.sliceFill(Array<Int64>()).size >= 1, true)
        @Expect(f.sliceFill(Array<UInt8>()).size >= 1, true)
        @Expect(f.sliceFill(Array<UInt16>()).size >= 1, true)
        @Expect(f.sliceFill(Array<UInt32>()).size >= 1, true)
        @Expect(f.sliceFill(Array<UInt64>()).size >= 1, true)
        @Expect(f.sliceFill(Array<Float32>()).size >= 1, true)
        @Expect(f.sliceFill(Array<Float64>()).size >= 1, true)
        @Expect(f.sliceFill(Array<Bool>()).size >= 1, true)
        let a = Faker(9522).sliceFill(Array<Int8>(3, repeat: 0))
        let b = Faker(9522).sliceFill(Array<Int8>(3, repeat: 0))
        @Expect(a.size, 3)
        for (i in 0..3) {
            @Expect(a[i], b[i])
        }
        let people = f.sliceFill(Array<TestInner>(), { _ => TestInner() })
        @Assert(people.size >= 1 && people.size <= 10)
        @Expect(people[0].label.size > 0, true)
        let pair = f.sliceFill(Array<TestInner>(2, repeat: TestInner()), { _ => TestInner() })
        @Expect(pair.size, 2)
        @Expect(pair[1].label.size > 0, true)
        let fakeables = f.sliceFill(Array<TestFakeableValue>(), { _ => TestFakeableValue() })
        @Assert(fakeables[0].label.startsWith("fake-"))
        let badError = testError({ => f.sliceFill(Array<TestBadValue>(), { _ => TestBadValue() }) })
        @Expect(badError.contains("FakeFillable or Fakeable"), true)
    }
}

func registerStructFakeTestLookups(): Unit {
    addFuncLookup("t_test_item", Info(
        display: "Test Item",
        output: "TestLookupItem",
        generate: Some({_f, _m, _i => TestLookupItem(label: "static-item")})
    ))
    addFuncLookup("t_test_str", Info(
        display: "Test Str",
        output: "TestLookupItem",
        params: [Param(field: "name", paramType: "string")],
        generate: Some({_f, m, i => TestLookupItem(label: i.getString(m, "name"))})
    ))
    addFuncLookup("t_test_str_plain", Info(
        display: "Test Str Plain",
        output: "string",
        params: [Param(field: "name", paramType: "string")],
        generate: Some({_f, m, i => i.getString(m, "name")})
    ))
    addFuncLookup("t_test_pair", Info(
        display: "Test Pair",
        output: "TestLookupItem",
        params: [Param(field: "a", paramType: "int"), Param(field: "b", paramType: "[]int")],
        generate: Some({_f, m, i =>
            let values = i.getIntArray(m, "b")
            TestLookupItem(label: "${i.getInt(m, "a")}:${values.size}")
        })
    ))
    addFuncLookup("t_test_nogen", Info(display: "Test NoGen", output: "string"))
    addFuncLookup("t_time_fixed", Info(output: "string", generate: Some({_f, _m, _i => "2021-11-26 15:22:00 +0000 UTC"})))
    addFuncLookup("t_time_unpadded", Info(output: "string", generate: Some({_f, _m, _i => "2021-3-4"})))
    addFuncLookup("t_time_trailing", Info(output: "string", generate: Some({_f, _m, _i => "2021-03-04T12:30:00Z"})))
    addFuncLookup("t_time_monotonic", Info(output: "string", generate: Some({_f, _m, _i => "2021-11-26 15:22:00 m=+0.123456789"})))
    addFuncLookup("t_time_dupzone", Info(output: "string", generate: Some({_f, _m, _i => "2021-11-26 15:22:00 +0545 +0545"})))
    addFuncLookup("t_time_zoned", Info(output: "string", generate: Some({_f, _m, _i => "2021-11-26T15:22:00+05:30"})))
    addFuncLookup("t_time_bad", Info(output: "string", generate: Some({_f, _m, _i => "not a time"})))
}

func testBadTag(f: Faker, kind: String, tag: String): Bool {
    if (kind == "int8") {
        let _ = fakeTagInt8(f, tag)
    } else if (kind == "int8s") {
        let _ = fakeTagInt8(f, tag)
    } else if (kind == "int16") {
        let _ = fakeTagInt16(f, tag)
    } else if (kind == "int32") {
        let _ = fakeTagInt32(f, tag)
    } else if (kind == "int64") {
        let _ = fakeTagInt64(f, tag)
    } else if (kind == "uint8") {
        let _ = fakeTagUInt8(f, tag)
    } else if (kind == "uint8n") {
        let _ = fakeTagUInt8(f, tag)
    } else if (kind == "uint16") {
        let _ = fakeTagUInt16(f, tag)
    } else if (kind == "uint32") {
        let _ = fakeTagUInt32(f, tag)
    } else if (kind == "uint64") {
        let _ = fakeTagUInt64(f, tag)
    } else if (kind == "float32") {
        let _ = fakeTagFloat32(f, tag)
    } else if (kind == "float32s") {
        let _ = fakeTagFloat32(f, tag)
    } else if (kind == "float64") {
        let _ = fakeTagFloat64(f, tag)
    } else if (kind == "float64s") {
        let _ = fakeTagFloat64(f, tag)
    } else if (kind == "bool") {
        let _ = fakeTagBool(f, tag)
    }
    return true
}
