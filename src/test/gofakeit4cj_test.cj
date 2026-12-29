package gofakeit4cj.test

import gofakeit4cj.*

import std.unittest.*
import std.unittest.testmacro.*
import std.convert.Parsable

@Test
class CoreTest {
    @TestCase
    func testSeedIsDeterministic(): Unit {
        let a = Faker(42)
        let b = Faker(42)
        let aName = a.name()
        let bName = b.name()
        let aEmail = a.email()
        let bEmail = b.email()
        let aAddress = a.address()
        let bAddress = b.address()
        let aDateTime = a.dateTime()
        let bDateTime = b.dateTime()
        let aInt = a.int64()
        let bInt = b.int64()
        @Expect(aName, bName)
        @Expect(aEmail, bEmail)
        @Expect(aAddress, bAddress)
        @Expect(aDateTime, bDateTime)
        @Expect(aInt, bInt)
        @Expect(a.seedValue(), 42u64)
    }

    @TestCase
    func testDifferentSeedsDiffer(): Unit {
        let a = Faker(1)
        let b = Faker(2)
        let aName = a.name()
        let bName = b.name()
        let aEmail = a.email()
        let bEmail = b.email()
        let aAddress = a.address()
        let bAddress = b.address()
        // Extremely unlikely that all three long strings match across seeds.
        let same = aName == bName && aEmail == bEmail && aAddress == bAddress
        @Expect(same, false)
    }

    @TestCase
    func testNumberBounds(): Unit {
        let f = Faker(7)
        for (_ in 0..200) {
            let v = f.number(1, 6)
            @Assert(v >= 1 && v <= 6)
        }
        @Expect(f.number(5, 5), 5)
        @Expect(f.number(-10, -10), -10)
        for (_ in 0..100) {
            let v = f.number(-100, -50)
            @Assert(v >= -100 && v <= -50)
        }
    }

    @TestCase
    func testNumberInvalidRangeThrows(): Unit {
        let f = Faker(1)
        var thrown = false
        try {
            let _ = f.number(10, 1)
        } catch (e: IllegalArgumentException) {
            thrown = true
        }
        @Expect(thrown, true)
    }

    @TestCase
    func testFloat64Range(): Unit {
        let f = Faker(3)
        for (_ in 0..100) {
            let v = f.float64()
            @Assert(v >= 0.0 && v < 1.0)
            let w = f.float64Range(-1.5, 2.5)
            @Assert(w >= -1.5 && w < 2.5)
        }
    }
}

@Test
class StringTest {
    @TestCase
    func testLetters(): Unit {
        let f = Faker(11)
        let l = f.letter()
        @Expect(l.size, 1)
        @Assert(l >= "a" && l <= "z")
        @Expect(f.letterN(0), "")
        @Expect(f.letterN(5).size, 5)
        @Expect(f.letterCase(true).size, 1)
    }

    @TestCase
    func testPatterns(): Unit {
        let f = Faker(12)
        let n = f.numerify("###-##")
        @Expect(n.size, 6)
        @Expect(n[3..4], "-")
        let l = f.lexify("??-??")
        @Expect(l.size, 5)
        @Expect(l[2..3], "-")
        let b = f.bothify("?#-?#")
        @Expect(b.size, 5)
        @Expect(b[2..3], "-")
    }

    @TestCase
    func testRandomString(): Unit {
        let f = Faker(13)
        @Expect(f.randomString(0), "")
        @Expect(f.randomString(16).size, 16)
        @Expect(f.randomString(["only"]), "only")
        @Expect(f.randomStringFrom(["x"], 4), "xxxx")
    }

    @TestCase
    func testShuffleStringKeepsMultiset(): Unit {
        let f = Faker(14)
        let original = "abcdefghij"
        let shuffled = f.shuffleString(original)
        @Expect(shuffled.size, original.size)
        let sortedA = f.shuffleString(original)
        for (c in original.runes()) {
            var countOriginal = 0
            var countShuffled = 0
            for (x in original.runes()) {
                if (x == c) {
                    countOriginal++
                }
            }
            for (x in shuffled.runes()) {
                if (x == c) {
                    countShuffled++
                }
            }
            @Expect(countShuffled, countOriginal)
        }
    }

    @TestCase
    func testUuid(): Unit {
        let f = Faker(15)
        let u = f.uuid()
        @Expect(u.size, 36)
        let parts = u.split("-")
        @Expect(parts.size, 5)
        @Expect(parts[0].size, 8)
        @Expect(parts[1].size, 4)
        @Expect(parts[2].size, 4)
        @Expect(parts[3].size, 4)
        @Expect(parts[4].size, 12)
        @Expect(parts[2].startsWith("4"), true)
    }

    @TestCase
    func testCapitalize(): Unit {
        let f = Faker(16)
        @Expect(f.capitalize("hello"), "Hello")
        @Expect(f.capitalize("World"), "World")
        @Expect(f.capitalize(""), "")
    }
}

@Test
class PersonTest {
    @TestCase
    func testPersonFields(): Unit {
        let f = Faker(21)
        for (_ in 0..50) {
            @Assert(f.firstNameMale().size > 0)
            @Assert(f.firstNameFemale().size > 0)
            @Assert(f.firstName().size > 0)
            @Assert(f.lastName().size > 0)
            @Assert(f.name().split(" ").size == 2)
            @Assert(f.nameMale().split(" ").size == 2)
            @Assert(f.nameFemale().split(" ").size == 2)
            @Assert(f.job().split(" ").size == 3)
        }
    }
}

@Test
class AddressTest {
    @TestCase
    func testAddress(): Unit {
        let f = Faker(31)
        let z = f.zip()
        @Expect(z.size, 5)
        let s = f.street()
        @Assert(s.size > 0)
        let a = f.address()
        @Assert(a.split(", ").size >= 2)
        let lat = f.latitude()
        let lon = f.longitude()
        @Assert(lat >= -90.0 && lat < 90.0)
        @Assert(lon >= -180.0 && lon < 180.0)
        @Assert(f.country().size > 0)
        @Expect(f.countryCode().size, 2)
        @Assert(f.timezone().split("/").size >= 2)
    }
}

@Test
class InternetTest {
    @TestCase
    func testInternet(): Unit {
        let f = Faker(41)
        let e = f.email()
        @Assert(e.split("@").size == 2)
        @Assert(e.split("@")[1].split(".").size >= 2)
        @Assert(f.safeEmail().split("@")[1].startsWith("example."))
        @Assert(f.freeEmail().split("@").size == 2)
        @Assert(f.url().startsWith("https://"))
        let ip = f.ipv4Address().split(".")
        @Expect(ip.size, 4)
        for (p in ip) {
            let v = Int64.parse(p)
            @Assert(v >= 0 && v <= 255)
        }
        let ip6 = f.ipv6Address().split(":")
        @Expect(ip6.size, 8)
        for (p in ip6) {
            @Expect(p.size, 4)
        }
        let mac = f.macAddress().split(":")
        @Expect(mac.size, 6)
        for (p in mac) {
            @Expect(p.size, 2)
        }
        @Expect(f.password().size, 14)
        @Expect(f.password(length: 5).size, 5)
        @Assert(f.userAgent().size > 10)
        @Expect(f.httpStatusCode().size, 3)
        @Assert(f.httpMethod().size >= 3)
        @Assert(f.imageUrl().startsWith("https://picsum.photos/"))
    }
}

@Test
class LoremTest {
    @TestCase
    func testLorem(): Unit {
        let f = Faker(51)
        @Expect(f.sentence(wordCount: 5).split(" ").size, 5)
        @Expect(f.sentence(wordCount: 8).split(" ").size, 8)
        @Expect(f.paragraph(paragraphCount: 2, sentenceCount: 3, wordCount: 4).split(" ").size, 2 * 3 * 4)
        @Expect(f.paragraph().split(" ").size, 3 * 4 * 8)
        @Assert(f.question().size > 3)
        @Assert(f.quoteText().size > 3)
    }
}

@Test
class ColorPhoneTimeTest {
    @TestCase
    func testColor(): Unit {
        let f = Faker(61)
        @Assert(f.color().size > 0)
        @Assert(f.safeColor().size > 0)
        let h = f.hexColor()
        @Expect(h.size, 7)
        @Assert(h.startsWith("#"))
        let rgb = f.rgbColor()
        @Expect(rgb.size, 3)
        for (c in rgb) {
            @Assert(c >= 0 && c <= 255)
        }
        @Assert(f.rgbColorString().startsWith("rgb("))
    }

    @TestCase
    func testPhone(): Unit {
        let f = Faker(62)
        @Expect(f.areaCode().size, 3)
        @Expect(f.exchangeCode().size, 3)
        @Expect(f.lineNumber().size, 4)
        @Expect(f.phone().size, 12)
        @Assert(f.phoneFormatted().startsWith("("))
        @Expect(f.tollFreePhone().size, 12)
        @Assert(f.e164Phone().startsWith("+1"))
        @Expect(f.e164Phone().size, 12)
    }

    @TestCase
    func testDateTime(): Unit {
        let f = Faker(63)
        let d = f.date()
        @Expect(d.size, 10)
        let parts = d.split("-")
        @Expect(parts.size, 3)
        @Expect(parts[0].size, 4)
        @Expect(parts[1].size, 2)
        @Expect(parts[2].size, 2)
        let inRange = f.dateRange("2024-01-01", "2024-01-31")
        @Assert(inRange.startsWith("2024-01-"))
        let reversed = f.dateRange("2024-01-31", "2024-01-01")
        @Assert(reversed.startsWith("2024-01-"))
        let dt = f.dateTime()
        @Expect(dt.size, 19)
        @Expect(dt.split(" ").size, 2)
        @Expect(f.timeString().size, 8)
        let yv = f.year()
        let mv = f.month()
        let dv = f.day()
        let hv = f.hour()
        let miv = f.minute()
        let sv = f.second()
        @Assert(yv >= 1970 && yv <= 2037)
        @Assert(mv >= 1 && mv <= 12)
        @Assert(dv >= 1 && dv <= 28)
        @Assert(hv >= 0 && hv <= 23)
        @Assert(miv >= 0 && miv <= 59)
        @Assert(sv >= 0 && sv <= 59)
        @Assert(f.monthString().size > 2)
        @Assert(f.weekday().size > 2)
    }
}

@Test
class FinanceBusinessTest {
    @TestCase
    func testFinance(): Unit {
        let f = Faker(71)
        @Expect(f.currencyShort().size, 3)
        @Assert(f.currencyLong().size > 3)
        @Assert(f.creditCardType().size > 3)
        let cc = f.creditCardNumber()
        @Expect(cc.size, 16)
        // Luhn verification.
        var sum = 0
        for (i in 1..17) {
            let digit = Int64.parse(cc[i - 1..i])
            var v = digit
            if (i % 2 == 1) {
                v = v * 2
                if (v > 9) {
                    v = v - 9
                }
            }
            sum = sum + v
        }
        @Expect(sum % 10, 0)
        @Expect(f.creditCardCvv().size, 3)
        @Expect(f.creditCardExp().size, 5)
        @Expect(f.barcode().size, 13)
    }

    @TestCase
    func testBusiness(): Unit {
        let f = Faker(72)
        @Assert(f.company().split(" ").size >= 2)
        @Assert(f.productName().split(" ").size == 2)
        @Assert(f.productCategory().size > 2)
        let price = f.productPrice()
        @Assert(price >= 1.0 && price < 1500.0)
    }
}
