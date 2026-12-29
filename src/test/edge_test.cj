package gofakeit4cj.test

import gofakeit4cj.*

import std.unittest.*
import std.unittest.testmacro.*

@Test
class CoreEdgeTest {
    @TestCase
    func testDefaultConstructorAndWideIntegers(): Unit {
        let f = Faker()
        @Expect(f.seedValue(), 0u64)
        let _ = f.bool()
        let _ = f.int64()
        let _ = f.uint64()
    }

    @TestCase
    func testInt64Below(): Unit {
        let f = Faker(101)
        @Expect(f.int64Below(0), 0)
        @Expect(f.int64Below(-7), 0)
        @Expect(f.int64Below(1), 0)
        for (_ in 0..50) {
            let v = f.int64Below(5)
            @Assert(v >= 0 && v < 5)
        }
    }

    @TestCase
    func testNumberFullRangeDoesNotOverflow(): Unit {
        let f = Faker(102)
        let a = f.number(Int64.Min, Int64.Max)
        let _ = a
        for (_ in 0..20) {
            let b = f.number(Int64.Min, 0)
            @Assert(b <= 0)
            let c = f.number(Int64.Min, Int64.Max - 1)
            @Assert(c < Int64.Max)
            let d = f.number(-5, Int64.Max)
            @Assert(d >= -5)
            let e = f.number(1, Int64.Max)
            @Assert(e >= 1)
            let g = f.number(Int64.Min + 1, Int64.Max)
            @Assert(g > Int64.Min)
        }
    }

    @TestCase
    func testNumberOrMin(): Unit {
        let f = Faker(103)
        @Expect(f.numberOrMin(5, 5), 5)
        @Expect(f.numberOrMin(9, 3), 9)
        for (_ in 0..30) {
            let v = f.numberOrMin(3, 9)
            @Assert(v >= 3 && v <= 9)
        }
    }

    @TestCase
    func testFloat64EdgeCases(): Unit {
        let f = Faker(104)
        @Expect(f.float64Below(0.0), 0.0)
        @Expect(f.float64Below(-1.5), 0.0)
        for (_ in 0..20) {
            let v = f.float64Below(2.0)
            @Assert(v >= 0.0 && v < 2.0)
        }
        @Expect(f.float64Range(3.0, 3.0), 3.0)
        var thrown = false
        try {
            let _ = f.float64Range(2.0, 1.0)
        } catch (e: IllegalArgumentException) {
            thrown = true
        }
        @Expect(thrown, true)
    }
}

@Test
class StringEdgeTest {
    @TestCase
    func testLetterCaseAndLengthEdges(): Unit {
        let f = Faker(111)
        let lower = f.letterCase(false)
        @Expect(lower.size, 1)
        @Assert(lower >= "a" && lower <= "z")
        @Expect(f.letterN(0), "")
        @Expect(f.letterN(-3), "")
        @Expect(f.randomString(-1), "")
        @Expect(f.randomString(Array<String>()), "")
        @Expect(f.randomStringFrom(Array<String>(), 3), "")
        @Expect(f.randomStringFrom(["a"], 0), "")
        @Expect(f.randomStringFrom(["a"], -1), "")
    }

    @TestCase
    func testEmptyPatterns(): Unit {
        let f = Faker(112)
        @Expect(f.lexify(""), "")
        @Expect(f.numerify(""), "")
        @Expect(f.bothify(""), "")
        @Expect(f.shuffleString(""), "")
    }

    @TestCase
    func testCapitalizeAndAsciiLowerEdges(): Unit {
        let f = Faker(113)
        @Expect(f.capitalize("1abc"), "1abc")
        @Expect(f.capitalize("a"), "A")
        @Expect(f.capitalize("zoo"), "Zoo")
        @Expect(asciiLower(""), "")
        @Expect(asciiLower("AbC1"), "abc1")
        @Expect(asciiLower("中文Ab"), "中文ab")
    }

    @TestCase
    func testHexDigit(): Unit {
        let f = Faker(114)
        let allowed: Array<String> = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f"]
        for (_ in 0..30) {
            let d = f.hexDigit()
            var ok = false
            for (x in allowed) {
                if (x == d) {
                    ok = true
                }
            }
            @Assert(ok)
        }
    }

    @TestCase
    func testShuffleUtf8String(): Unit {
        let f = Faker(115)
        let s = f.shuffleString("你好abc")
        @Expect(s.size, "你好abc".size)
        @Expect(f.shuffleString("x"), "x")
    }
}

@Test
class PersonAddressEdgeTest {
    @TestCase
    func testRemainingPersonFields(): Unit {
        let f = Faker(121)
        for (_ in 0..30) {
            @Assert(f.namePrefix().size > 0)
            @Assert(f.nameSuffix().size > 0)
            @Assert(f.hobby().size > 0)
        }
    }

    @TestCase
    func testRemainingAddressFields(): Unit {
        let f = Faker(122)
        for (_ in 0..30) {
            @Assert(f.state().size > 2)
            @Assert(f.streetPrefix().size > 2)
        }
    }
}

@Test
class LoremInternetEdgeTest {
    @TestCase
    func testEmptySentenceAndParagraph(): Unit {
        let f = Faker(131)
        @Expect(f.sentence(wordCount: 0), "")
        @Expect(f.sentence(wordCount: -2), "")
        @Expect(f.paragraph(paragraphCount: 0, sentenceCount: 2, wordCount: 3), "")
        @Expect(f.paragraph(paragraphCount: 1, sentenceCount: 0, wordCount: 3), "")
    }

    @TestCase
    func testPasswordLengthEdges(): Unit {
        let f = Faker(132)
        @Expect(f.password(length: 0), "")
        @Expect(f.password(length: -5), "")
        @Expect(f.password(length: 1).size, 1)
    }
}

@Test
class DateTimeEdgeTest {
    @TestCase
    func testPaddingHelpers(): Unit {
        @Expect(pad2(0), "00")
        @Expect(pad2(9), "09")
        @Expect(pad2(10), "10")
        @Expect(pad2(99), "99")
        @Expect(pad2(-1), "-1")
        @Expect(pad4(7), "0007")
        @Expect(pad4(42), "0042")
        @Expect(pad4(2026), "2026")
        @Expect(pad4(20260), "20260")
    }

    @TestCase
    func testCalendarHelpers(): Unit {
        @Expect(isLeapYear(2000), true)
        @Expect(isLeapYear(1900), false)
        @Expect(isLeapYear(2024), true)
        @Expect(isLeapYear(2023), false)
        @Expect(daysInMonthOf(2024, 2), 29)
        @Expect(daysInMonthOf(2023, 2), 28)
        @Expect(daysInMonthOf(2024, 4), 30)
        @Expect(daysInMonthOf(2024, 1), 31)
        @Expect(daysInMonthOf(2024, 12), 31)
    }

    @TestCase
    func testCivilRoundTrips(): Unit {
        @Expect(daysFromCivil(1970, 1, 1), 0)
        @Expect(daysFromCivil(2024, 2, 29) - daysFromCivil(2024, 2, 28), 1)
        // Year 0 is a valid proleptic Gregorian year and exercises the negative-era path.
        let (y1, m1, d1) = civilFromDays(daysFromCivil(0, 1, 1))
        @Expect(y1, 0)
        @Expect(m1, 1)
        @Expect(d1, 1)
        let (y2, m2, d2) = civilFromDays(daysFromCivil(-1, 12, 31))
        @Expect(y2, -1)
        @Expect(m2, 12)
        @Expect(d2, 31)
        // A far negative day number exercises the negative-z era path.
        let (y3, m3, d3) = civilFromDays(-800000)
        @Expect(daysFromCivil(y3, m3, d3), -800000)
    }

    @TestCase
    func testInvalidDatesThrow(): Unit {
        let f = Faker(141)
        var thrown = 0
        try {
            let _ = f.dateRange("2024-01", "2024-02-01")
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.dateRange("2024-13-01", "2024-12-01")
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.dateRange("2024-02-30", "2024-03-01")
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.dateRange("2023-02-29", "2023-03-01")
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 4)
        // Leap day and year-0 dates are valid through the public API.
        @Expect(f.dateRange("2024-02-29", "2024-02-29"), "2024-02-29")
        @Expect(f.dateRange("0000-03-01", "0000-03-01"), "0000-03-01")
        @Expect(f.dateRange("0001-01-01", "0001-01-01"), "0001-01-01")
    }

    @TestCase
    func testUnixTimeAndNanosecond(): Unit {
        let f = Faker(142)
        for (_ in 0..50) {
            let u = f.unixTime()
            @Assert(u >= 0 && u <= 2000000000)
            let n = f.nanosecond()
            @Assert(n >= 0 && n <= 999999999)
        }
    }
}
