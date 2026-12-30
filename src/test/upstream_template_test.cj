package gofakeit4cj.test

import gofakeit4cj.*

import std.unittest.*
import std.unittest.testmacro.*
import std.convert.Parsable

// Coverage and behaviour tests for upstream_template.cj (template engine, error/template-driven functions,
// app/person/payment/finance helpers and Weighted).
@Test
class UpstreamTemplateTest {
    @TestCase
    func testGenerateTokensAndParams(): Unit {
        let f = Faker(5001)
        @Expect(f.generate("no tokens"), "no tokens")
        @Expect(f.generate("{unknown}"), "{unknown}")
        let one = f.generate("{firstname}")
        @Assert(one.size > 0)
        let numeric = f.generate("{number:5,60}")
        let n = Int64.parse(numeric)
        @Assert(n >= 5 && n <= 60)
        let defaultNum = Int64.parse(f.generate("{number}"))
        @Assert(defaultNum >= -2147483648 && defaultNum <= 2147483647)
        let repeatA = Faker(5003).generate("{firstname}-{number:1,9}")
        let repeatB = Faker(5003).generate("{firstname}-{number:1,9}")
        @Expect(repeatA, repeatB)
        let dateText = f.generate("{date}")
        @Assert(dateText.contains("T") && dateText.size >= 20)
        let diceToken = f.generate("{dice:2,[6]}")
        @Assert(diceToken.contains("[") && !diceToken.contains("{"))
        let splitError = testError({ => f.generate("{dice:2,[6}") })
        @Expect(splitError.contains("missing ending ]"), true)
        let blankParams = Int64.parse(f.generate("{number: }"))
        @Assert(blankParams >= -2147483648 && blankParams <= 2147483647)
        var hashes = f.generate("##??")
        @Expect(hashes.size, 4)
        @Expect(f.generate(""), "")
        let allTokens = "{adjective}{adjectivedescriptive}{adverb}{adverbdegree}{adverbfrequencydefinite}" +
            "{adverbfrequencyindefinite}{adverbmanner}{adverbtimedefinite}{adverbtimeindefinite}{animal}" +
            "{animaltype}{appversion}{beerhop}{beerstyle}{beeryeast}{blurb}{bookauthor}{bookgenre}{booktitle}" +
            "{buzzword}{carfueltype}{carmaker}{carmodel}{celebrityactor}{celebritybusiness}{celebritysport}" +
            "{city}{color}{company}{connectivecasual}{connectivecomparative}{connectiveexamplify}{connectivelisting}" +
            "{connectivetime}{connectivecomplaint}{country}{date}{emoji}{emojicategory}{emojitag}{errorobject}" +
            "{firstname}{gamertag}{hackerabbreviation}{hackeradjective}{hackeringverb}{hackernoun}{hackerverb}" +
            "{hipsterword}{hobby}{httpmethod}{inputname}{interjection}{jobtitle}{language}{lastname}{letter}" +
            "{moviegenre}{noun}{nounabstract}{nouncommon}{nounconcrete}{number:1,9}{petname}{prepositioncompound}" +
            "{prepositiondouble}{prepositionsimple}{productaudience}{productbenefit}{productcategory}" +
            "{productdimension}{productfeature}{productmaterial}{productname}{productsuffix}{productusecase}" +
            "{programminglanguage}{pronoundemonstrative}{pronounindefinite}{pronounpersonal}{pronounpossessive}" +
            "{pronounrelative}{safecolor}{school}{songgenre}{time}{uuid}{verb}{verbaction}{verbhelping}" +
            "{verbintransitive}{verblinking}{verbtransitive}"
        let filled = f.generate(allTokens)
        @Assert(filled.size > 0)
        @Expect(filled.contains("{"), false)
        @Expect(f.generate("{unclosed"), "{unclosed")
    }

    @TestCase
    func testEmojiAndErrors(): Unit {
        let f = Faker(5002)
        for (_ in 0..40) {
            @Assert(f.emoji().size > 0)
            @Assert(f.emojiSentence().size > 0)
            @Assert(f.error().size > 0)
            @Assert(f.errorObject().size > 0)
            @Assert(f.errorDatabase().size > 0)
            @Assert(f.errorGRPC().size > 0)
            @Assert(f.errorHTTP().size > 0)
            @Assert(f.errorHTTPClient().size > 0)
            @Assert(f.errorHTTPServer().size > 0)
            @Assert(f.errorRuntime().size > 0)
            @Assert(f.errorValidation().size > 0)
        }
    }

    @TestCase
    func testTemplateDrivenTextFunctions(): Unit {
        let f = Faker(5003)
        for (_ in 0..60) {
            @Assert(f.hackerPhrase().size > 0)
            @Assert(f.hipsterSentence().size > 0)
            @Assert(f.hipsterParagraph().size > 0)
            @Assert(f.slogan().size > 0)
            @Assert(f.comment().size > 0)
            @Assert(f.apiUserAgent().size > 0)
            @Assert(f.socialMedia().size > 0)
            @Assert(f.bio().size > 0)
        }
        @Expect(sentenceCase("Hello. World! ok? fine"), "Hello. World! Ok? Fine")
        @Expect(joinStrings(["a", "b", "c"], "-"), "a-b-c")
        @Expect(joinStrings(["a"], "-"), "a")
        @Expect(pad3(5), "005")
        @Expect(pad3(42), "042")
        @Expect(pad3(123), "123")
        @Expect(pad3(-1), "-1")
    }

    @TestCase
    func testProductAndAppFunctions(): Unit {
        let f = Faker(5004)
        for (_ in 0..40) {
            let aud = f.productAudience()
            @Assert(aud.size >= 1 && aud.size <= 2)
            if (aud.size == 2) {
                @Assert(aud[0] != aud[1])
            }
            @Assert(f.productDescription().size > 0)
            @Assert(f.appName().size > 0)
            @Expect(f.appVersion().split(".").size, 3)
            @Assert(f.appAuthor().size > 0)
        }
        for (_ in 0..30) {
            let upc = f.productUPC()
            @Expect(upc.size, 12)
            var sum = 0
            for (i in 0..12) {
                var d = Int64.parse(upc[i..i + 1])
                if (i % 2 == 0) {
                    d = d * 3
                }
                sum = sum + d
            }
            @Expect(sum % 10, 0)
        }
    }

    @TestCase
    func testPersonExtras(): Unit {
        let f = Faker(5005)
        for (_ in 0..40) {
            let a = f.age()
            @Assert(a >= 0 && a <= 100)
            let s = f.ssn()
            @Expect(s.size, 9)
            let area = Int64.parse(s[0..3])
            @Assert(area >= 1 && area <= 899 && area != 666)
            let e = f.ein()
            let parts = e.split("-")
            @Expect(parts.size, 2)
            @Expect(parts[0].size, 2)
            @Expect(parts[1].size, 7)
            let g = f.gender()
            @Assert(g == "male" || g == "female")
        }
    }

    @TestCase
    func testPaymentFinanceWeighted(): Unit {
        let f = Faker(5006)
        for (_ in 0..20) {
            let p = f.price(1.0, 2.0)
            @Assert(p >= 1.0 && p < 2.0)
            @Expect(f.price(1.25, 1.25), 1.25)
            let r = f.achRouting()
            @Expect(r.size, 9)
            let weights: Array<Int64> = [3, 7, 1, 3, 7, 1, 3, 7]
            var sum = 0
            for (i in 0..8) {
                sum = sum + weights[i] * Int64.parse(r[i..i + 1])
            }
            @Expect((sum + Int64.parse(r[8..9])) % 10, 0)
            @Expect(f.achAccount().size, 12)
            let c = f.cusip()
            @Expect(c.size, 9)
            @Expect(f.cusipChecksum(c[0..8]), c[8..9])
            let i = f.isin()
            @Expect(i.size, 12)
            @Expect(f.isinChecksum(i[0..11]), i[11..12])
        }
        var thrown = 0
        try {
            let _ = f.price(2.0, 1.0)
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        let nums: Array<Int64> = [10, 20, 30]
        @Expect(f.weighted([7], [1.0]), 7)
        @Expect(f.weighted([5, 6], [1.0, 0.0]), 5)
        for (_ in 0..30) {
            let v = f.weighted(nums, [1.0, 1.0, 1.0])
            @Assert(v == 10 || v == 20 || v == 30)
        }
        try {
            let _ = f.weighted(Array<Int64>(), [1.0])
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.weighted([1, 2], [1.0])
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.weighted([1, 2], [0.0, 0.0])
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        try {
            let _ = f.weighted([1, 2], Array<Float64>())
        } catch (e: IllegalArgumentException) {
            thrown++
        }
        @Expect(thrown, 5)
    }
}
