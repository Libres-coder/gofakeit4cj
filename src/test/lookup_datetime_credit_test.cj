package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.ArrayList
import std.convert.Parsable
import std.time.DateTime
import std.unittest.*
import std.unittest.testmacro.*

// Tests for src/lookup_datetime_layout.cj, the date/daterange/time/timerange
// and creditcardnumber lookup callbacks, and CreditCardOptions.

func testLayoutParse(layout: String, value: String): LayoutDateTime {
    return testUnwrap(layoutParseLayout(layout, value), LayoutDateTime(year: -1))
}

func testLayoutNone(layout: String, value: String): Unit {
    @Assert(layoutParseLayout(layout, value).isNone())
}

func testLayoutParams(pairs: Array<(String, String)>): MapParams {
    let params = newMapParams()
    for (pair in pairs) {
        params.add(pair[0], pair[1])
    }
    return params
}

@Test
class LookupDatetimeCreditTest {
    @TestCase
    func testJavaFormatConversion(): Unit {
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd"), "2006-01-02")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy/MM/dd"), "2006/01/02")
        @Expect(javaDateTimeFormatToGolangFormat("MM/dd/yyyy"), "01/02/2006")
        @Expect(javaDateTimeFormatToGolangFormat("dd/MM/yyyy"), "02/01/2006")
        @Expect(javaDateTimeFormatToGolangFormat("dd.MM.yyyy"), "02.01.2006")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss"), "2006-01-02 15:04:05")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd'T'HH:mm:ss"), "2006-01-02T15:04:05")
        @Expect(javaDateTimeFormatToGolangFormat("dd MMMM yyyy"), "02 January 2006")
        @Expect(javaDateTimeFormatToGolangFormat("dd MMM yyyy"), "02 Jan 2006")
        @Expect(javaDateTimeFormatToGolangFormat("EEEE, dd MMMM yyyy HH:mm:ss"), "Monday, 02 January 2006 15:04:05")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd hh:mm:ss a"), "2006-01-02 03:04:05 pm")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd hh:mm:ss aa"), "2006-01-02 03:04:05 PM")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss Z"), "2006-01-02 15:04:05 -07")
        @Expect(javaDateTimeFormatToGolangFormat("yyyyMMdd"), "20060102")
        @Expect(javaDateTimeFormatToGolangFormat("yyyyMMddHHmmss"), "20060102150405")
        @Expect(javaDateTimeFormatToGolangFormat("yyyyMMdd'T'HHmmss"), "20060102T150405")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-ddTHH:mm:ss"), "2006-01-02T15:04:05")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-ddTHH:mm:ssZ"), "2006-01-02T15:04:05-07")
        @Expect(javaDateTimeFormatToGolangFormat("yyyyMMddTHHmmss"), "20060102T150405")
        @Expect(javaDateTimeFormatToGolangFormat("ddMMMyyyy"), "02Jan2006")
        @Expect(javaDateTimeFormatToGolangFormat("HH:mmZ"), "15:04-07")
        @Expect(javaDateTimeFormatToGolangFormat("EEE, d MMM yyyy HH:mm:ss Z"), "Mon, 2 Jan 2006 15:04:05 -07")
        @Expect(javaDateTimeFormatToGolangFormat("EE dd/MM"), "Mon 02/01")
        @Expect(javaDateTimeFormatToGolangFormat("EEEddMMM"), "Mon02Jan")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss.S"), "2006-01-02 15:04:05.0")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss.SS"), "2006-01-02 15:04:05.00")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss,SSSSSS"), "2006-01-02 15:04:05,000000")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss.SSSSSSSSS"), "2006-01-02 15:04:05.000000000")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd HH:mm:ss zzz"), "2006-01-02 15:04:05 MST")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd'T'HH:mm:ssX"), "2006-01-02T15:04:05Z07")
        @Expect(javaDateTimeFormatToGolangFormat("yyyyMMdd'T'HHmmssXX"), "20060102T150405Z0700")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd'T'HH:mm:ss.SSSXXX"), "2006-01-02T15:04:05.000Z07:00")
        @Expect(javaDateTimeFormatToGolangFormat("day dd"), "day 02")
        @Expect(javaDateTimeFormatToGolangFormat("São Paulo, 02/01/2006"), "São Paulo, 02/01/2006")
        @Expect(javaDateTimeFormatToGolangFormat("20060102"), "20060102")
        @Expect(javaDateTimeFormatToGolangFormat("02 January 2006"), "02 January 2006")
        @Expect(javaDateTimeFormatToGolangFormat("2006-01-02T15:04:05Z07:00"), "2006-01-02T15:04:05Z07:00")
        @Expect(javaDateTimeFormatToGolangFormat("HHmmsszz:zz"), "150405Z07:00")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd'T'HH:mm:sszz:zz"), "2006-01-02T15:04:05Z07:00")
        @Expect(javaDateTimeFormatToGolangFormat("HH:mm:ss.SSSzz:zz"), "15:04:05.000Z07:00")
        @Expect(javaDateTimeFormatToGolangFormat("buzz:zz"), "buzz:zz")
        @Expect(javaDateTimeFormatToGolangFormat("yyyy-MM-dd 'at' HH:mm o''clock"), "2006-01-02 at 15:04 o'clock")
        @Expect(javaDateTimeFormatToGolangFormat("'unterminated"), "unterminated")
        @Expect(javaDateTimeFormatToGolangFormat("SSS ddd yy E z MM M s y d H h m"), "000 _2 06 Mon MST 01 1 5 06 2 15 3 4")
        @Expect(javaDateTimeFormatToGolangFormat("zzzz Z"), "Z0700 -07")
        @Expect(javaDateTimeFormatToGolangFormat("'a''b'"), "a'b")
        @Expect(javaDateTimeFormatToGolangFormat("HH:mm zz:zz"), "15:04 Z07:00")
    }

    @TestCase
    func testLayoutFormatting(): Unit {
        let dt = LayoutDateTime(year: 2006, month: 1, day: 2, hour: 15, minute: 4, second: 5, nano: 123456789)
        @Expect(layoutFormatDateTime(dt, RFC3339_LAYOUT), "2006-01-02T15:04:05Z")
        @Expect(layoutFormatDateTime(dt, RFC3339_NANO_LAYOUT), "2006-01-02T15:04:05.123456789Z")
        @Expect(layoutFormatDateTime(dt, "2006-01-02T15:04:05.000Z07:00"), "2006-01-02T15:04:05.123Z")
        @Expect(layoutFormatDateTime(dt, ANSIC_LAYOUT), "Mon Jan  2 15:04:05 2006")
        @Expect(layoutFormatDateTime(dt, "Monday, 02 January 2006 15:04:05 PM"), "Monday, 02 January 2006 15:04:05 PM")
        @Expect(layoutFormatDateTime(dt, "Mon Jan _2 3:04:05 pm"), "Mon Jan  2 3:04:05 pm")
        @Expect(layoutFormatDateTime(dt, "06/1/2 03:4:5"), "06/1/2 03:4:5")
        @Expect(layoutFormatDateTime(dt, "002 __2"), "002   2")
        @Expect(layoutFormatDateTime(dt, "MST -0700 -07:00 -070000 -07:00:00 -07 Z0700 Z07:00 Z070000 Z07:00:00 Z07"), "UTC +0000 +00:00 +000000 +00:00:00 +00 Z Z Z Z Z")
        let dt2 = LayoutDateTime(year: 2020, month: 12, day: 26, hour: 0, minute: 5, second: 6, nano: 0)
        @Expect(layoutFormatDateTime(dt2, "2006-01-_2 03:04:05.999999999 pm 002 __2"), "2020-12-26 12:05:06 am 361 361")
        let dt3 = LayoutDateTime(year: 2021, month: 1, day: 5, hour: 12, minute: 0, second: 0, nano: 5)
        @Expect(layoutFormatDateTime(dt3, "_2 3 pm ::002::__2::.999"), " 5 12 pm ::005::  5::")
        @Expect(layoutFormatDateTime(dt, "2006-01-02T15:04:05.999"), "2006-01-02T15:04:05.123")
        @Expect(layoutFormatDateTime(dt, "2006-01-02 15:04:05,000000"), "2006-01-02 15:04:05,123456")
        @Expect(layoutFormatDateTime(dt3, "002 02 000 04 05"), "005 05 000 00 00")
        let out = ArrayList<Byte>()
        layoutFormatToken(out, "unknown", 0, dt3, 0, b'.')
        @Expect(out.size, 0)
        @Expect(layoutSliceString("a".toArray(), 1, 1), "")
        @Expect(layoutWeekdayIndex(-1), 2)
        @Expect(layoutWeekdayIndex(-10), 0)
        @Expect(layoutWeekdayIndex(-5), 5)
        @Expect(layoutDateTimeCompare(dt3, dt3), 0)
        let later = LayoutDateTime(year: 2021, month: 1, day: 5, hour: 12, minute: 0, second: 0, nano: 6)
        let earlierSec = LayoutDateTime(year: 2021, month: 1, day: 5, hour: 11, minute: 59, second: 59, nano: 999)
        @Expect(layoutDateTimeCompare(dt3, later), -1)
        @Expect(layoutDateTimeCompare(later, dt3), 1)
        @Expect(layoutDateTimeCompare(dt3, earlierSec), 1)
        @Expect(layoutDateTimeCompare(earlierSec, dt3), -1)
        @Expect(layoutClockOnSafeDay(dt3).year, 2021)
        @Expect(layoutClockOnSafeDay(LayoutDateTime(year: 0, hour: 1, minute: 2, second: 3, nano: 4)).year, 2000)
    }

    @TestCase
    func testLayoutParsing(): Unit {
        let leap = testLayoutParse("2006-01-02 15:04:05.999999999", "2024-02-29 23:59:58.5")
        @Expect(leap.year, 2024)
        @Expect(leap.month, 2)
        @Expect(leap.day, 29)
        @Expect(leap.hour, 23)
        @Expect(leap.nano, 500000000)
        let y69 = testLayoutParse("06-01-02 03:04:05 PM", "69-12-31 12:05:06 AM")
        @Expect(y69.year, 1969)
        @Expect(y69.hour, 0)
        let y68 = testLayoutParse("06-01-02 03:04:05 pm", "68-01-02 03:04:05 pm")
        @Expect(y68.year, 2068)
        @Expect(y68.hour, 15)
        let long = testLayoutParse("Monday, 02 January 2006", "Friday, 31 December 2021")
        @Expect(long.month, 12)
        @Expect(long.day, 31)
        let short = testLayoutParse("Mon, 02 Jan 2006 15:04:05 MST", "Tue, 02 Jan 2006 15:04:05 UTC")
        @Expect(short.month, 1)
        let weekdayAbbr = testUnwrap(fakeParseStructDateTime(javaDateTimeFormatToGolangFormat("EEE, dd MMM yyyy HH:mm:ss"), "Mon, 8 Jan 1912 3:4:5"), LayoutDateTime(year: -1))
        @Expect(weekdayAbbr.year, 1912)
        @Expect(weekdayAbbr.month, 1)
        @Expect(weekdayAbbr.day, 8)
        @Expect(weekdayAbbr.hour, 3)
        @Expect(testLayoutParse("2006-01-02 15:04:05,000000", "2020-01-02 03:04:05,7").nano, 700000000)
        let compact = testLayoutParse("1/2/06 3:4:5 pm", "1/2/06 3:4:5 pm")
        @Expect(compact.year, 2006)
        @Expect(compact.hour, 15)
        let padded = testLayoutParse("2006-01-_2", "2006-01- 5")
        @Expect(padded.day, 5)
        @Expect(testLayoutParse("2006-01-_2", "2006-01-12").day, 12)
        let yday = testLayoutParse("2006-002", "2020-060")
        @Expect(yday.month, 2)
        @Expect(yday.day, 29)
        @Expect(testLayoutParse("2006-__2", "2020- 60").day, 29)
        let fixedFrac = testLayoutParse("2006-01-02T15:04:05.000", "2020-01-02T03:04:05.7")
        @Expect(fixedFrac.nano, 700000000)
        let optional = testLayoutParse("2006-01-02T15:04:05.999", "2020-01-02T03:04:05")
        @Expect(optional.nano, 0)
        let zulu = testLayoutParse("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00Z")
        @Expect(zulu.offset, 0)
        let offset = testLayoutParse("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00+02:30")
        @Expect(layoutDateTimeToUtc(offset).hour, 9)
        @Expect(layoutDateTimeToUtc(offset).minute, 30)
        @Expect(testLayoutParse("2006-01-02T15:04:05Z0700", "2020-01-01T12:00:00+0230").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05Z0700", "2020-01-01T12:00:00Z").offset, 0)
        @Expect(testLayoutParse("2006-01-02T15:04:05Z070000", "2020-01-01T12:00:00+023000").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05Z07:00:00", "2020-01-01T12:00:00+02:30:00").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05-07:00", "2020-01-01T12:00:00+02:30").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05-0700", "2020-01-01T12:00:00+0230").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05-070000", "2020-01-01T12:00:00+023000").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05-07:00:00", "2020-01-01T12:00:00+02:30:00").offset, 9000)
        @Expect(testLayoutParse("2006-01-02T15:04:05-07", "2020-01-01T12:00:00-02").offset, -7200)
        @Expect(testLayoutParse("2006-01-02T15:04:05Z07", "2020-01-01T12:00:00Z").offset, 0)
        @Expect(testLayoutParse("2006-01-02T15:04:05Z07", "2020-01-01T12:00:00+03").offset, 10800)
        let morning = testLayoutParse("2006-01-02 03:04:05 PM", "2020-01-02 12:04:05 AM")
        @Expect(morning.hour, 0)
        let noon = testLayoutParse("2006-01-02 03:04:05 PM", "2020-01-02 12:04:05 PM")
        @Expect(noon.hour, 12)
        let twelve = testLayoutParse("2006-01-02 3:04:05 pm", "2020-01-02 3:04:05 pm")
        @Expect(twelve.hour, 15)
        let noonLower = testLayoutParse("2006-01-02 3:04:05 pm", "2020-01-02 12:04:05 am")
        @Expect(noonLower.hour, 0)
        @Expect(testLayoutParse("2006-01-02 15:04:05", "2020-01-02 24:00:00").year, -1)
        testLayoutNone("2006", "abcd")
        testLayoutNone("06", "ab")
        testLayoutNone("2006-01-02", "2020-00-01")
        testLayoutNone("2006-01-02", "2020-13-01")
        testLayoutNone("2006-01-02", "2021-02-29")
        testLayoutNone("January 2006", "Foo 2006")
        testLayoutNone("Jan 2006", "Foo 2006")
        testLayoutNone("Monday 2006", "Funday 2006")
        testLayoutNone("Mon 2006", "Funday 2006")
        testLayoutNone("2006-1-2", "2020-1-0")
        testLayoutNone("2006-01-02", "2020-01-0x")
        testLayoutNone("2006-01-_2", "2020-01-xx")
        testLayoutNone("2006-01-02 15", "2020-01-02 xx")
        testLayoutNone("2006-01-02 15", "2020-01-02 24")
        testLayoutNone("2006-01-02 03", "2020-01-02 13")
        testLayoutNone("2006-01-02 03", "2020-01-02 00")
        testLayoutNone("2006-01-02 3", "2020-01-02 0x")
        testLayoutNone("15:04", "ab:00")
        testLayoutNone("15:4", "12:xx")
        testLayoutNone("15:04:05", "12:00:xx")
        testLayoutNone("15:04:5", "12:00:xx")
        testLayoutNone("2006-002", "2020-000")
        testLayoutNone("2006-002", "2001-366")
        testLayoutNone("2006-01-02 03:04 PM", "2020-01-02 03:04 XM")
        testLayoutNone("2006-01-02 03:04 pm", "2020-01-02 03:04 xm")
        testLayoutNone("2006-01-02T15:04:05.000", "2020-01-02T03:04:05")
        testLayoutNone("2006-01-02T15:04:05.000", "2020-01-02T03:04:05.")
        testLayoutNone("2006-01-02T15:04:05.999", "2020-01-02T03:04:05.")
        testLayoutNone("MST", "123")
        testLayoutNone("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00X")
        testLayoutNone("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00+ab:00")
        testLayoutNone("2006-01-02T15:04:05-07:00", "2020-01-01T12:00:00")
        testLayoutNone("2006-01-02T15:04:05-07:00:00", "2020-01-01T12:00:00+02:30")
        testLayoutNone("2006-01-02T15:04:05.000", "2020-01-02T03:04:05.12x")
        testLayoutNone("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00+02:xx")
        testLayoutNone("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00+0200")
        testLayoutNone("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00+24:00")
        testLayoutNone("2006-01-02T15:04:05Z07:00", "2020-01-01T12:00:00+02:60")
        testLayoutNone("2006-01-02T15:04:05Z07:00:00", "2020-01-01T12:00:00+02:30:xx")
        testLayoutNone("2006-01-02T15:04:05Z07:00:00", "2020-01-01T12:00:00+02:30:60")
        testLayoutNone("2006-01-02T15:04:05Z07:00:00", "2020-01-01T12:00:00+02:30:00x")
        testLayoutNone("2006-01-02", "2020-01")
        testLayoutNone("2006-01-02", "2020-01-02x")
        testLayoutNone("2006-01-02 15:04:05", "2020-01-02 12:60:00")
        testLayoutNone("2006-01-02 15:04:05", "2020-01-02 12:00:60")
        testLayoutNone("2006", "")
        testLayoutNone("", "x")
        let badFraction = layoutParseFraction("12".toArray(), 0, true)
        @Expect(badFraction[0], -1)
        let plainToken = layoutTokenAt("x".toArray(), 0)
        @Expect(plainToken[0], "")
        let commaFrac = testLayoutParse("2006-01-02T15:04:05,000", "2020-01-02T03:04:05,12")
        @Expect(commaFrac.nano, 120000000)
    }

    @TestCase
    func testDateAndTimeLookups(): Unit {
        for (format in ["ANSIC", "UnixDate", "RubyDate", "RFC822", "RFC822Z", "RFC850", "RFC1123", "RFC1123Z", "RFC3339", "RFC3339Nano"]) {
            let info = testInfoOf(getFuncLookup("date"))
            let text = testAnyAsString(testGenerateOf(info)(Faker(8101), None, info))
            @Assert(text.size >= 10)
        }
        let dateInfo = testInfoOf(getFuncLookup("date"))
        let javaDate = testAnyAsString(testGenerateOf(dateInfo)(Faker(8102), testLayoutParams([("format", "yyyy-MM-dd")]), dateInfo))
        @Expect(javaDate.size, 10)
        @Expect(javaDate[4..5], "-")
        let emptyDate = testAnyAsString(testGenerateOf(dateInfo)(Faker(8102), testLayoutParams([("format", "garbage")]), dateInfo))
        @Expect(emptyDate, "garbage")
        let defaultDate = testAnyAsString(testGenerateOf(dateInfo)(Faker(8100), None, dateInfo))
        @Expect(defaultDate.size, 20)
        @Expect(defaultDate[10..11], "T")
        let timeInfo = testInfoOf(getFuncLookup("time"))
        let defaultTime = testAnyAsString(testGenerateOf(timeInfo)(Faker(8103), None, timeInfo))
        @Expect(defaultTime.size, 8)
        @Expect(defaultTime[2..3], ":")
        let time24 = testAnyAsString(testGenerateOf(timeInfo)(Faker(8103), testLayoutParams([("format", "HH:mm")]), timeInfo))
        @Expect(time24.size, 5)
        let time12 = testAnyAsString(testGenerateOf(timeInfo)(Faker(8103), testLayoutParams([("format", "hh:mm a")]), timeInfo))
        @Expect(time12.size, 8)
        @Assert(time12.endsWith(" am") || time12.endsWith(" pm"))
        let timeShort = testAnyAsString(testGenerateOf(timeInfo)(Faker(8103), testLayoutParams([("format", "H:mm")]), timeInfo))
        @Assert(timeShort.contains(":"))
    }

    @TestCase
    func testDateRangeLookup(): Unit {
        let info = testInfoOf(getFuncLookup("daterange"))
        let generate = testGenerateOf(info)
        let text = testAnyAsString(generate(Faker(8104), testLayoutParams([("startdate", "2024-01-01"), ("enddate", "2024-12-31"), ("format", "yyyy-MM-dd")]), info))
        @Expect(text.size, 10)
        @Expect(text[0..4], "2024")
        let reversed = testAnyAsString(generate(Faker(8104), testLayoutParams([("startdate", "2024-12-31"), ("enddate", "2024-01-01"), ("format", "yyyy-MM-dd")]), info))
        @Expect(reversed[0..4], "2024")
        let withTime = testAnyAsString(generate(Faker(8105), testLayoutParams([("startdate", "2024-01-01 00:00:00"), ("enddate", "2024-01-01 23:59:59"), ("format", "yyyy-MM-dd HH:mm:ss")]), info))
        @Expect(withTime.size, 19)
        let zoned = testAnyAsString(generate(Faker(8106), testLayoutParams([("startdate", "2020-01-01T08:00:00+0200"), ("enddate", "2020-01-01T08:00:00+0200"), ("format", "yyyy-MM-dd'T'HH:mm:ssZZ")]), info))
        @Expect(zoned, "2020-01-01T06:00:00+0000")
        let oldText = testAnyAsString(generate(Faker(8107), testLayoutParams([("startdate", "1600-01-01"), ("enddate", "1600-01-03"), ("format", "yyyy-MM-dd")]), info))
        @Expect(oldText[0..4], "1600")
        let oldReverse = testAnyAsString(generate(Faker(8107), testLayoutParams([("startdate", "1600-01-03"), ("enddate", "1600-01-01"), ("format", "yyyy-MM-dd")]), info))
        @Expect(oldReverse[0..4], "1600")
        let sameSec = testLayoutParams([("startdate", "1600-01-01 00:00:00"), ("enddate", "1600-01-01 00:00:00"), ("format", "yyyy-MM-dd HH:mm:ss")])
        @Expect(testAnyAsString(generate(Faker(8108), sameSec, info)), "1600-01-01 00:00:00")
        let base = LayoutDateTime(year: 1600, month: 1, day: 1)
        let baseSec = layoutDateTimeUnixSeconds(base)
        for (seed in 1..200) {
            let f = Faker(UInt64(seed))
            let start = layoutDateTimeFromUnix(baseSec, 100)
            let end = layoutDateTimeFromUnix(baseSec + 2, 900)
            let picked = layoutRandomDateTimeBetween(f, start, end)
            @Assert(layoutDateTimeCompare(picked, start) >= 0 && layoutDateTimeCompare(picked, end) <= 0)
        }
        var messages = 0
        try {
            generate(Faker(8109), testLayoutParams([("startdate", "bad"), ("enddate", "2024-01-01"), ("format", "yyyy-MM-dd")]), info)
        } catch (e: IllegalArgumentException) {
            messages = messages + 1
            @Assert(e.message.contains("parsing time"))
        }
        try {
            generate(Faker(8109), testLayoutParams([("startdate", "2024-01-01"), ("enddate", "bad"), ("format", "yyyy-MM-dd")]), info)
        } catch (e: IllegalArgumentException) {
            messages = messages + 1
            @Assert(e.message.contains("parsing time"))
        }
        @Expect(messages, 2)
    }

    @TestCase
    func testTimeRangeLookup(): Unit {
        let info = testInfoOf(getFuncLookup("timerange"))
        let generate = testGenerateOf(info)
        let defaultTime = testAnyAsString(generate(Faker(8110), None, info))
        @Expect(defaultTime.size, 8)
        @Expect(defaultTime[2..3], ":")
        let rangeTime = testAnyAsString(generate(Faker(8111), testLayoutParams([("starttime", "08:00:00"), ("endtime", "09:00:00"), ("format", "HH:mm:ss")]), info))
        @Assert(rangeTime >= "08:00:00" && rangeTime <= "09:00:00")
        let ampm = testAnyAsString(generate(Faker(8112), testLayoutParams([("starttime", "08:00:00 am"), ("endtime", "09:00:00 am"), ("format", "hh:mm:ss a")]), info))
        @Assert(ampm.endsWith(" am"))
        let withDate = testAnyAsString(generate(Faker(8113), testLayoutParams([("starttime", "2020-05-01 00:00:00"), ("endtime", "2020-05-01 23:59:59"), ("format", "yyyy-MM-dd HH:mm:ss")]), info))
        @Assert(withDate.startsWith("2020-05-01 "))
        let badStart = testAnyAsString(generate(Faker(8114), testLayoutParams([("starttime", "bad"), ("endtime", "01:00:00"), ("format", "HH:mm:ss")]), info))
        @Expect(badStart.size, 8)
        let badEnd = testAnyAsString(generate(Faker(8114), testLayoutParams([("starttime", "22:00:00"), ("endtime", "bad"), ("format", "HH:mm:ss")]), info))
        @Expect(badEnd.size, 8)
        let badBoth = testAnyAsString(generate(Faker(8114), testLayoutParams([("starttime", "x"), ("endtime", "y"), ("format", "HH:mm:ss")]), info))
        @Expect(badBoth.size, 8)
        let reversed = testAnyAsString(generate(Faker(8115), testLayoutParams([("starttime", "20:00:00"), ("endtime", "21:00:00"), ("format", "HH:mm:ss")]), info))
        @Expect(reversed.size, 8)
        let offset = testAnyAsString(generate(Faker(8116), testLayoutParams([("starttime", "2020-01-01 08:00:00 +0200"), ("endtime", "2020-01-01 08:00:00 +0200"), ("format", "yyyy-MM-dd HH:mm:ss ZZ")]), info))
        @Expect(offset, "2020-01-01 06:00:00 +0000")
        let far = testAnyAsString(generate(Faker(8117), testLayoutParams([("starttime", "1600-01-01 00:00:00"), ("endtime", "1600-01-01 00:00:00"), ("format", "yyyy-MM-dd HH:mm:ss")]), info))
        @Expect(far, "2000-01-01 00:00:00")
        @Expect(layoutFormatDateTime(layoutDateTimeFromUnixNano(-1500000000), "2006-01-02 15:04:05.999999999"), "1969-12-31 23:59:58.5")
    }

    @TestCase
    func testCreditCardOptions(): Unit {
        let table = creditCardSpecTable()
        @Expect(table.size, 12)
        @Expect(creditCardSpecTable().size, 12)
        for (typeName in D_CREDIT_CARD_TYPES) {
            let f = Faker(8200)
            let number = f.creditCardNumber(CreditCardOptions(types: [typeName]))
            @Assert(creditCardLuhnValid(number))
            @Assert(number.size >= 12 && number.size <= 19)
        }
        let f = Faker(8201)
        let defaultNumber = f.creditCardNumber(CreditCardOptions())
        @Assert(creditCardLuhnValid(defaultNumber))
        for (pair in table) {
            for (seed in 1..21) {
                let want = Faker(UInt64(seed)).creditCardNumber(CreditCardOptions(types: [pair[0]], gaps: true))
                let got = Faker(UInt64(seed)).creditCardNumber(CreditCardOptions(types: [pair[1].display], gaps: true))
                @Expect(got, want)
            }
        }
        let amexByDisplay = Faker(11).generate("{creditcardnumber:American Express}")
        @Expect(amexByDisplay.size, 15)
        @Assert(amexByDisplay.startsWith("34") || amexByDisplay.startsWith("37"))
        let unknown = f.creditCardNumber(CreditCardOptions(types: ["unknown-card"]))
        @Assert(creditCardLuhnValid(unknown))
        let bins = f.creditCardNumber(CreditCardOptions(types: ["visa"], bins: ["0123"]))
        @Expect(bins.size, 16)
        @Expect(bins[0..4], "0123")
        @Assert(creditCardLuhnValid(bins))
        let longBin = f.creditCardNumber(CreditCardOptions(types: ["american-express"], bins: ["3782822463100053"]))
        @Expect(longBin.size, 15)
        @Assert(creditCardLuhnValid(longBin))
        let gap = f.creditCardNumber(CreditCardOptions(types: ["visa"], gaps: true))
        @Expect(gap.size, 19)
        @Expect(gap[4..5], " ")
        @Expect(gap[9..10], " ")
        @Expect(gap[14..15], " ")
        for (seed in 1..50) {
            let carry = Faker(UInt64(seed)).creditCardNumber(CreditCardOptions(types: ["visa"], bins: ["411199999999998"]))
            @Assert(creditCardLuhnValid(carry))
            @Assert(carry.startsWith("411199999999998"))
        }
        let keep = CreditCardOptions(types: ["visa"], gaps: true)
        let _ = f.creditCardNumber(keep)
        @Expect(keep.types.size, 1)
        @Assert(keep.gaps)
        @Expect(creditCardFormatValue(12345u64, 3), "12345")
        @Expect(creditCardFormatValue(1u64, 3), "001")
        @Assert(!creditCardLuhnValid("12a"))
        @Assert(creditCardLuhnValid("4111111111111111"))
        let info = testInfoOf(getFuncLookup("creditcardnumber"))
        let generate = testGenerateOf(info)
        let lookupDefault = testAnyAsString(generate(Faker(8202), None, info))
        @Assert(creditCardLuhnValid(lookupDefault))
        let lookupGap = testAnyAsString(generate(Faker(8203), testLayoutParams([("gaps", "true")]), info))
        @Assert(lookupGap.contains(" "))
        let lookupBin = testAnyAsString(generate(Faker(8204), testLayoutParams([("types", "visa"), ("bins", "4111"), ("gaps", "false")]), info))
        @Expect(lookupBin[0..4], "4111")
        @Expect(lookupBin.size, 16)
        let lookupAll = testAnyAsString(generate(Faker(8205), testLayoutParams([("types", "all")]), info))
        @Assert(creditCardLuhnValid(lookupAll))
        let lookupBadType = testAnyAsString(generate(Faker(8206), testLayoutParams([("types", "bogus")]), info))
        @Assert(creditCardLuhnValid(lookupBadType))

        let displays: Array<String> = ["Visa", "Mastercard", "American Express", "Diners Club", "Discover", "JCB", "UnionPay", "Maestro", "Elo", "Hiper", "Hipercard"]
        let draws = Faker(8207)
        var sawAmex = false
        for (_ in 0..100) {
            let brand = draws.creditCardType()
            var known = false
            for (display in displays) {
                if (display == brand) {
                    known = true
                }
            }
            @Assert(known)
            let number = draws.creditCardNumber()
            @Assert(creditCardLuhnValid(number))
            @Assert(number.size >= 12 && number.size <= 19)
            let card = draws.creditCard()
            @Assert(card.cardType.size > 0)
            @Assert(creditCardLuhnValid(card.number))
            @Expect(card.exp.size, 5)
            @Assert(card.cvv.size == 3 || card.cvv.size == 4)
            if (card.cardType == "American Express") {
                sawAmex = true
                @Expect(card.number.size, 15)
                @Expect(card.cvv.size, 4)
            }
        }
        @Assert(sawAmex)
        let exp = draws.creditCardExp()
        @Expect(exp.size, 5)
        @Expect(exp[2..3], "/")
        let month = Int64.parse(exp[0..2])
        let year = Int64.parse(exp[3..5])
        let currentYear = DateTime.now().year - 2000
        @Assert(month >= 1 && month <= 12)
        @Assert(year >= currentYear + 1 && year <= currentYear + 10)
        let cvv = draws.creditCardCvv()
        @Expect(cvv.size, 3)
        for (c in cvv.runes()) {
            @Assert(c >= r'0' && c <= r'9')
        }
    }
}
