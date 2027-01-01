package gofakeit4cj.test

import gofakeit4cj.*

import std.unittest.*
import std.unittest.testmacro.*

// Coverage and behaviour tests for the hand-written batch-2 port (upstream_more.cj).
@Test
class UpstreamMoreTest {
    @TestCase
    func testAddressRangesAndUnit(): Unit {
        let f = Faker(4001)
        for (_ in 0..20) {
            @Assert(f.unit().contains(" "))
            let lat = f.latitudeInRange(-45.0, 45.0)
            @Assert(lat >= -45.0 && lat < 45.0)
            let lon = f.longitudeInRange(-120.0, 120.0)
            @Assert(lon >= -120.0 && lon < 120.0)
        }
        var thrown = 0
        try {
            let _ = f.latitudeInRange(10.0, 5.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.latitudeInRange(-91.0, 5.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.latitudeInRange(0.0, 91.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.longitudeInRange(10.0, 5.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.longitudeInRange(-181.0, 5.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.longitudeInRange(0.0, 181.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 6)
    }

    @TestCase
    func testAirlineAndBeerAndFood(): Unit {
        let f = Faker(4002)
        for (_ in 0..20) {
            let fn = f.airlineFlightNumber()
            @Assert(fn.size >= 3 && fn.size <= 6)
            @Expect(f.airlineRecordLocator().size, 6)
            let seat = f.airlineSeat()
            @Assert(seat.size >= 2 && seat.size <= 3)
            @Assert(f.beerAlcohol().endsWith("%"))
            @Assert(f.beerIbu().endsWith(" IBU"))
            @Assert(f.beerBlg().endsWith("°Blg"))
            @Assert(f.breakfast().size > 0)
            @Assert(f.lunch().size > 0)
            @Assert(f.dinner().size > 0)
            @Assert(f.drink().size > 0)
            @Assert(f.snack().size > 0)
            @Assert(f.dessert().size > 0)
        }
        @Expect(formatOneDecimal(5.25), "5.3")
        @Expect(formatOneDecimal(2.0), "2.0")
        @Expect(articleFor("apple"), "an")
        @Expect(articleFor("banana"), "a")
        @Expect(articleFor(""), "")
        @Expect(articleFor("hour"), "an")
        @Expect(articleFor("Honest"), "an")
        @Expect(articleFor("heir"), "an")
        @Expect(articleFor("union"), "a")
        @Expect(articleFor("unicorn"), "a")
        @Expect(articleFor("one"), "a")
        @Expect(articleFor("European"), "a")
        @Expect(articleFor("umbrella"), "an")
        @Expect(slugPart("Hello, World! 42"), "helloworld42")
    }

    @TestCase
    func testColorsAndTimeZoneOffset(): Unit {
        let f = Faker(4003)
        for (_ in 0..20) {
            @Expect(f.niceColors().size, 5)
            let hsl = f.hslColor()
            @Expect(hsl.size, 3)
            @Assert(hsl[0] >= 0 && hsl[0] <= 360)
            @Assert(hsl[1] >= 0 && hsl[1] <= 100)
            @Assert(hsl[2] >= 0 && hsl[2] <= 100)
            let off = f.timeZoneOffset()
            @Assert(off >= -12.0 && off <= 14.0)
        }
    }

    @TestCase
    func testInternetExtras(): Unit {
        let f = Faker(4004)
        let slug = f.urlSlug()
        @Expect(slug.split("-").size, 3)
        @Expect(f.urlSlug(words: 2).split("-").size, 2)
        @Expect(f.urlSlug(words: 0).split("-").size, 3)
        for (_ in 0..40) {
            let code = f.httpStatusCodeSimple()
            @Assert(code >= 100 && code <= 599)
            @Assert(f.logLevel("general").size > 0)
            @Assert(f.logLevel("syslog").size > 0)
            @Assert(f.logLevel("apache").size > 0)
            @Assert(f.logLevel("unknown").size > 0)
            @Assert(f.chromeUserAgent().size > 20)
            @Assert(f.firefoxUserAgent().size > 20)
            @Assert(f.safariUserAgent().size > 20)
            @Assert(f.operaUserAgent().size > 20)
        }
    }

    @TestCase
    func testMiscAndNumbers(): Unit {
        let f = Faker(4005)
        for (_ in 0..20) {
            let coin = f.flipACoin()
            @Assert(coin == "Heads" || coin == "Tails")
        }
        @Expect(f.uintN(0u64), 0u64)
        for (_ in 0..20) {
            @Assert(f.uintN(10u64) < 10u64)
        }
        let _ = f.uint()
        let _ = f.uint8()
        let _ = f.uint16()
        let _ = f.uint32()
        @Expect(f.uintRange(5u64, 5u64), 5u64)
        for (_ in 0..20) {
            let ur = f.uintRange(10u64, 20u64)
            @Assert(ur >= 10u64 && ur <= 20u64)
            let ir = f.intRange(-5, 5)
            @Assert(ir >= -5 && ir <= 5)
        }
        var thrown = 0
        try {
            let _ = f.uintRange(9u64, 3u64)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 1)
        let big = f.uintRange(0u64, UInt64.Max)
        let _ = big
        let _ = f.uintRange(UInt64.Max - 1u64, UInt64.Max)
        @Expect(f.intN(0), 0)
        @Expect(f.intN(-5), 0)
        for (_ in 0..20) {
            let iv = f.intN(4)
            @Assert(iv >= 0 && iv < 4)
        }
        let _ = f.int()
        let _ = f.int8()
        let _ = f.int16()
        let _ = f.int32()
        let f32 = f.float32()
        @Assert(f32 >= 0.0 && f32 < 1.0)
        @Expect(f.float32Range(2.5, 2.5), 2.5)
        for (_ in 0..20) {
            let v = f.float32Range(-1.5, 1.5)
            @Assert(v >= -1.5 && v < 1.5)
        }
        thrown = 0
        try {
            let _ = f.float32Range(2.0, 1.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 1)
    }

    @TestCase
    func testNumberCollectionsAndHex(): Unit {
        let f = Faker(4006)
        let ints: Array<Int64> = [1, 2, 3, 4, 5]
        f.shuffleInts(ints)
        var sum = 0
        for (v in ints) {
            sum += v
        }
        @Expect(sum, 15)
        let empty = Array<Int64>()
        f.shuffleInts(empty)
        f.shuffleInts([7])
        @Expect(f.randomInt(Array<Int64>()), 0)
        @Expect(f.randomInt([9]), 9)
        for (_ in 0..20) {
            let r = f.randomInt([1, 2, 3])
            @Assert(r >= 1 && r <= 3)
        }
        @Expect(f.randomUint(Array<UInt64>()), 0u64)
        @Expect(f.randomUint([9u64]), 9u64)
        for (_ in 0..20) {
            let r = f.randomUint([1u64, 2u64])
            @Assert(r >= 1u64 && r <= 2u64)
        }
        @Expect(f.hexUint(0).size, 2)
        @Expect(f.hexUint(8).size, 4)
        @Expect(f.hexUint(64).size, 18)
        @Assert(f.hexUint(32).startsWith("0x"))
        let strs: Array<String> = ["a", "b", "c"]
        f.shuffleStrings(strs)
        @Assert(strs.size == 3)
    }

    @TestCase
    func testStringExtrasAndId(): Unit {
        let f = Faker(4007)
        let allowed = "23456789abcdefgghjkmnpqrstuvwxyz"
        for (_ in 0..30) {
            let v = f.vowel()
            @Expect(v.size, 1)
            @Assert("aeiou".contains(v))
        }
        for (_ in 0..10) {
            let id = f.id()
            @Expect(id.size, 20)
            for (i in 0..20) {
                @Assert(allowed.contains(id[i..i + 1]))
            }
        }
        @Expect(f.digit().size, 1)
        @Expect(f.digitN(0).size, 1)
        @Expect(f.digitN(4).size, 4)
        @Expect(f.digitN(-1), "")
    }

    @TestCase
    func testGameAndWordAggregates(): Unit {
        let f = Faker(4008)
        for (_ in 0..80) {
            @Assert(f.gamertag().size > 0)
            @Assert(f.adjective().size > 0)
            @Assert(f.adverb().size > 0)
            @Assert(f.connective().size > 0)
            @Assert(f.noun().size > 0)
            @Assert(f.nounProper().size > 0)
            @Assert(f.preposition().size > 0)
            @Assert(f.pronoun().size > 0)
            @Assert(f.verb().size > 0)
        }
        let d0 = f.dice(0, Array<Int64>())
        @Expect(d0.size, 0)
        let d1 = f.dice(3, Array<Int64>())
        @Expect(d1.size, 3)
        for (v in d1) {
            @Assert(v >= 1 && v <= 6)
        }
        let d2 = f.dice(2, [4, 8])
        @Expect(d2.size, 2)
        @Assert(d2[0] >= 1 && d2[0] <= 4)
        @Assert(d2[1] >= 1 && d2[1] <= 8)
        let d3 = f.dice(3, [6])
        @Expect(d3.size, 3)
        for (v in d3) {
            @Assert(v >= 1 && v <= 6)
        }
    }

    @TestCase
    func testTextExtras(): Unit {
        let f = Faker(4009)
        @Expect(f.loremIpsumSentence(0), "")
        @Expect(f.loremIpsumSentence(-3), "")
        let s = f.loremIpsumSentence(4)
        @Assert(s.endsWith("."))
        @Expect(f.loremIpsumParagraph(0, 2, 3, "\n"), "")
        @Expect(f.loremIpsumParagraph(1, 0, 3, "\n"), "")
        @Expect(f.loremIpsumParagraph(1, 2, 0, "\n"), "")
        let p = f.loremIpsumParagraph(2, 2, 3, "\n\n")
        @Assert(p.contains("\n\n"))
        for (_ in 0..80) {
            @Assert(f.phraseNoun().size > 0)
            @Assert(f.phraseAdverb().size > 0)
            @Assert(f.phrasePreposition().size > 0)
            @Assert(f.phraseVerb().size > 0)
        }
    }

    @TestCase
    func testNiceColorsReturnsIndependentPalette(): Unit {
        let palette = Faker(11).niceColors()
        let first = palette[0]
        palette[0] = "changed"
        @Expect(Faker(11).niceColors()[0], first)
    }

    @TestCase
    func testUpstreamDataAndLookupCorrections(): Unit {
        for (desc in D_PRODUCT_DESCRIPTION) {
            @Assert(!desc.contains(" a {adjectivedescriptive}"))
            @Assert(!desc.contains(" an {adjectivedescriptive}"))
        }
        @Assert(D_ANIMAL_CAT.contains("Toybob"))
        @Assert(!D_ANIMAL_CAT.contains("Kurilian Bobtail, or Kuril Islands Bobtail"))
        @Assert(D_FOOD_FRUIT.contains("Mangosteen"))
        @Assert(!D_FOOD_FRUIT.contains("Mangostine"))
        @Assert(D_WORD_NOUN_CONCRETE.contains("guava"))
        @Assert(!D_WORD_NOUN_CONCRETE.contains("gauva"))
        for (verb in ["delay", "underestimate", "violate"]) {
            @Assert(D_WORD_VERB_TRANSITIVE.contains(verb))
        }
        @Assert(!D_WORD_VERB_TRANSITIVE.contains("understimate"))
        @Assert(!D_WORD_VERB_TRANSITIVE.contains("viplate"))
        @Assert(D_FILES_MIME_TYPE.contains("drawing/x-dwf"))
        @Assert(!D_FILES_MIME_TYPE.contains("drawing/x-dwf (old)"))
        let weekday = testInfoOf(getFuncLookup("weekday"))
        @Expect(weekday.description, "Name of a day of the week, Monday to Sunday")
        @Assert(weekday.aliases.contains("day of the week"))
        @Assert(weekday.keywords.contains("sunday"))
    }
}
