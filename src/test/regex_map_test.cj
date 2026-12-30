package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.ArrayList
import std.collection.HashMap
import std.convert.Parsable
import std.unittest.*
import std.unittest.testmacro.*

// Tests for the RE2 regex generator (src/regex.cj), the map generator
// (src/map.cj), their lookup entries and the template placeholder fallback.

func testRegexAllIn(text: String, allowed: String): Bool {
    let set = allowed.toRuneArray()
    for (c in text.runes()) {
        if (!set.contains(c)) {
            return false
        }
    }
    return true
}

func testRegexAllDigits(text: String): Bool {
    return testRegexAllIn(text, "0123456789")
}

func testRegexIsWordChar(c: Rune): Bool {
    return (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z') || (c >= r'0' && c <= r'9') || c == r'_'
}

func testRegexIsAsciiLetter(c: Rune): Bool {
    return (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z')
}

func testRegexNestedOk(pattern: String, got: String): Bool {
    if (pattern == "(((a+)+)+)+") {
        return testRegexAllIn(got, "a") && got.size >= 1
    }
    if (pattern == "((((a*)*)*)*)*") {
        return testRegexAllIn(got, "a")
    }
    if (pattern == "((((ab)+c)+d)+e)+f") {
        return testRegexAllIn(got, "abcdef") && got.size >= 6 && got.endsWith("f")
    }
    if (pattern == "(((a+)+)+)+b{5}c") {
        return testRegexAllIn(got, "abc") && got.endsWith("bbbbbc")
    }
    if (pattern == "(((x*)*)*|((y+)+)+)+z") {
        return testRegexAllIn(got, "xyz") && got.endsWith("z")
    }
    if (pattern == "((a+){3,5}){4}") {
        return testRegexAllIn(got, "a") && got.size >= 12 && got.size <= 200
    }
    if (pattern == "(((é+)+)+)+") {
        return testRegexAllIn(got, "é") && got.size >= 2 && got.toRuneArray().size >= 1
    }
    if (pattern == "((((\\w+\\s)+)+)+)+\\d{3}") {
        let runes = got.toRuneArray()
        if (runes.size < 5) {
            return false
        }
        var endedWithDigits = true
        for (i in (runes.size - 3)..runes.size) {
            if (runes[i] < r'0' || runes[i] > r'9') {
                endedWithDigits = false
            }
        }
        if (!endedWithDigits) {
            return false
        }
        for (c in got.runes()) {
            if (c == r' ' || c == r'\t' || c == r'\n' || c == r'\r' || c == r'\f') {
                return true
            }
        }
        return false
    }
    return false
}

func testMapValueKind(value: Any): Int64 {
    match (value) {
        case text: String =>
            @Assert(text.size > 0)
            return 0
        case number: Int64 =>
            @Assert(number >= 1 && number <= 10000000)
            return 1
        case number: Float32 =>
            @Assert(Float64(number) >= 1.0 && Float64(number) < 1000000.0)
            return 2
        case items: Array<String> =>
            @Assert(items.size >= 3 && items.size <= 10)
            for (item in items) {
                @Assert(item.size > 0)
            }
            return 3
        case nested: HashMap<String, Any> =>
            @Expect(nested.size, 1)
            for (pair in nested) {
                @Assert(pair[0].size > 0)
                let innerKind = testMapValueKind(pair[1])
                @Assert(innerKind >= 0 && innerKind <= 3)
            }
            return 4
        case _ => return -1
    }
}

func testJoinTokenGenerate(f: Faker, m: ?MapParams, info: Info): Any {
    let a = info.getString(m, "a")
    let b = info.getString(m, "b")
    return "${a}-${b}-${f.seedValue()}"
}

@Test
class RegexMapTest {
    @TestCase
    func testRegexExamples(): Unit {
        let f = Faker(9001)
        let six = f.regex("[abcdef]{5}")
        @Expect(six.size, 5)
        @Assert(testRegexAllIn(six, "abcdef"))
        let upper = f.regex("[[:upper:]]{5}")
        @Expect(upper.size, 5)
        @Assert(testRegexAllIn(upper, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"))
        let word = f.regex("(hello|world|whats|up)")
        @Assert(word == "hello" || word == "world" || word == "whats" || word == "up")
        let email = f.regex("^[a-z]{5,10}@[a-z]{5,10}\\.(com|net|org)$")
        let parts = email.split("@")
        @Expect(parts.size, 2)
        @Assert(parts[0].size >= 5 && parts[0].size <= 10)
        @Assert(testRegexAllIn(parts[0], "abcdefghijklmnopqrstuvwxyz"))
        let domain = parts[1].split(".")
        @Expect(domain.size, 2)
        @Assert(domain[0].size >= 5 && domain[0].size <= 10)
        @Assert(testRegexAllIn(domain[0], "abcdefghijklmnopqrstuvwxyz"))
        @Assert(domain[1] == "com" || domain[1] == "net" || domain[1] == "org")
        @Expect(f.regex(""), "")
        @Expect(f.regex("abc"), "abc")
    }

    @TestCase
    func testRegexCommonPatterns(): Unit {
        let f = Faker(9002)
        let digits = f.regex("^\\d+$")
        @Assert(testRegexAllDigits(digits) && digits.size >= 1)
        let nonDigits = f.regex("\\D{3}")
        @Expect(nonDigits.size, 3)
        @Assert(!testRegexAllIn(nonDigits, "0123456789"))
        let zs = f.regex("Z{2,5}")
        @Assert(testRegexAllIn(zs, "Z") && zs.size >= 2 && zs.size <= 5)
        let noOne = f.regex("[^1]{3,5}")
        @Assert(noOne.size >= 3 && noOne.size <= 5 && !noOne.contains("1"))
        let abdef = f.regex("(ab|bc)def")
        @Assert(abdef == "abdef" || abdef == "bcdef")
        let opt123 = f.regex("((123)?){3}")
        @Assert(opt123 == "" || opt123 == "123" || opt123 == "123123" || opt123 == "123123123")
        let noHex = f.regex("[^abcdef]{5}")
        @Expect(noHex.size, 5)
        @Assert(!testRegexAllIn(noHex, "abcdef"))
        let letters = f.regex("[a-zA-Z]{100}")
        @Expect(letters.size, 100)
        @Assert(testRegexAllIn(letters, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"))
        let notLowerSpace = f.regex("[^0-5a-z\\s]{5}")
        @Expect(notLowerSpace.size, 5)
        for (c in notLowerSpace.runes()) {
            @Assert(!(c >= r'0' && c <= r'5') && !(c >= r'a' && c <= r'z'))
            @Assert(c > r' ' && c != r'\t' && c != r'\n')
        }
        let mixed = f.regex("123[0-2]+.*\\w{3}")
        @Assert(mixed.startsWith("123") && mixed.size >= 7)
        let tail = mixed.toRuneArray()
        for (i in (tail.size - 3)..tail.size) {
            @Assert(testRegexIsWordChar(tail[i]))
        }
    }

    @TestCase
    func testRegexDateIp(): Unit {
        let f = Faker(9003)
        let date = f.regex("^\\d{1,2}[/](1[0-2]|[1-9])[/]((19|20)\\d{2})$")
        let parts = date.split("/")
        @Expect(parts.size, 3)
        let day = Int64.parse(parts[0])
        let month = Int64.parse(parts[1])
        @Assert(day >= 1 && day <= 31 && month >= 1 && month <= 12)
        @Expect(parts[2].size, 4)
        @Assert(parts[2].startsWith("19") || parts[2].startsWith("20"))
        let ip = f.regex("^((25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])\\.){3}(25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])$")
        let octets = ip.split(".")
        @Expect(octets.size, 4)
        for (octet in octets) {
            let value = Int64.parse(octet)
            @Assert(value >= 0 && value <= 255)
        }
        let email = f.regex("^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$")
        let mail = email.split("@")
        @Expect(mail.size, 2)
        @Assert(mail[0].size > 0 && mail[1].size > 0 && !email.contains(" "))
    }

    @TestCase
    func testRegexLongRepeats(): Unit {
        let f = Faker(9004)
        let a = f.regex("a{1000}")
        @Expect(a.size, 1000)
        @Assert(testRegexAllIn(a, "a"))
        let digits = f.regex("\\d{1000}")
        @Expect(digits.size, 1000)
        @Assert(testRegexAllDigits(digits))
        let xs = f.regex("x{700}$")
        @Expect(xs.size, 700)
        @Assert(testRegexAllIn(xs, "x"))
        let lower = f.regex("^[a-z]{999}$")
        @Expect(lower.size, 999)
        @Assert(testRegexAllIn(lower, "abcdefghijklmnopqrstuvwxyz"))
        let pairs = f.regex("(ab){500}")
        @Expect(pairs.size, 1000)
        var i = 0
        while (i < pairs.size) {
            @Expect(pairs[i..i + 2], "ab")
            i += 2
        }
        let noDigits = f.regex("[^0-9]{600}")
        @Expect(noDigits.size, 600)
        @Assert(!testRegexAllIn(noDigits, "0123456789"))
        let words = f.regex("\\w{900}!")
        @Expect(words.size, 901)
        @Assert(words.endsWith("!"))
        @Assert(testRegexAllIn(words[0..900], "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"))
    }

    @TestCase
    func testRegexNestedRepeats(): Unit {
        let f = Faker(9005)
        let patterns = [
            "(((a+)+)+)+",
            "((((a*)*)*)*)*",
            "((((ab)+c)+d)+e)+f",
            "(((a+)+)+)+b{5}c",
            "(((x*)*)*|((y+)+)+)+z",
            "((a+){3,5}){4}",
            "(((é+)+)+)+",
            "((((\\w+\\s)+)+)+)+\\d{3}"
        ]
        for (pattern in patterns) {
            for (_ in 0..40) {
                let got = f.regex(pattern)
                @Assert(testRegexNestedOk(pattern, got))
            }
        }
    }

    @TestCase
    func testRegexAlternateFits(): Unit {
        let f = Faker(9006)
        let digitCases = ["X|[0-9]{500}", "X|[^0-9]{500}", "X|é{300}"]
        for (pattern in digitCases) {
            var longCount = 0
            for (_ in 0..80) {
                let got = f.regex(pattern)
                if (got != "X") {
                    longCount++
                    @Assert(got.toRuneArray().size == 300 || got.toRuneArray().size == 500)
                }
            }
            @Assert(longCount > 0)
        }
        var neverLong = 0
        for (_ in 0..80) {
            @Expect(f.regex("X|é{500}"), "X")
            @Expect(f.regex("X|\\x{10000}{500}"), "X")
            let wide = f.regex("X|\\x{10000}{300}")
            if (wide != "X") {
                neverLong++
                let runes = wide.toRuneArray()
                @Expect(runes.size, 300)
                @Expect(UInt32(runes[0]), UInt32(0x10000))
            }
        }
        @Assert(neverLong > 0)
    }

    @TestCase
    func testRegexRepeatDistribution(): Unit {
        let f = Faker(9007)
        let starCounts = Array<Int64>(11, repeat: 0)
        for (_ in 0..2000) {
            let got = f.regex("a*")
            @Assert(testRegexAllIn(got, "a"))
            starCounts[got.size]++
        }
        @Assert(starCounts[0] > 0 && starCounts[10] > 0)
        var starSeen = 0
        for (count in starCounts) {
            if (count > 0) {
                starSeen++
            }
        }
        @Assert(starSeen >= 9)
        let plusCounts = Array<Int64>(11, repeat: 0)
        for (_ in 0..2000) {
            let got = f.regex("a+")
            @Assert(testRegexAllIn(got, "a") && got.size >= 1 && got.size <= 10)
            plusCounts[got.size]++
        }
        @Assert(plusCounts[1] > 0 && plusCounts[10] > 0)
        var plusSeen = 0
        for (count in plusCounts) {
            if (count > 0) {
                plusSeen++
            }
        }
        @Assert(plusSeen >= 9)
    }

    @TestCase
    func testRegexFlagsAndAnchors(): Unit {
        let f = Faker(9008)
        var sawUpper = false
        var sawUpperInNeg = false
        for (_ in 0..40) {
            let alpha = f.regex("(?i)[a-z]{20}")
            @Expect(alpha.size, 20)
            @Assert(testRegexAllIn(alpha, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"))
            if (!testRegexAllIn(alpha, "abcdefghijklmnopqrstuvwxyz")) {
                sawUpper = true
            }
            let neg = f.regex("(?i)[^a]{20}")
            @Expect(neg.size, 20)
            @Assert(!neg.contains("a") && !neg.contains("A"))
            if (!testRegexAllIn(neg, "abcdefghijklmnopqrstuvwxyz")) {
                sawUpperInNeg = true
            }
        }
        @Assert(sawUpper && sawUpperInNeg)
        let dots = f.regex("(?s).{5}")
        @Expect(dots.toRuneArray().size, 5)
        @Expect(f.regex("(?m)^abc$"), "abc")
        @Expect(f.regex("\\Axy\\z"), "xy")
        @Expect(f.regex("\\bword\\b"), "word")
        @Expect(f.regex("\\Bword\\B"), "word")
        let scoped = f.regex("(?i:ab)cd")
        @Expect(scoped.size, 4)
        @Assert(testRegexAllIn(scoped[0..2], "aAbB") && scoped.endsWith("cd"))
        let cleared = f.regex("(?i)a(?-i)b")
        @Assert(cleared.size == 2 && cleared[1..2] == "b")
        let ungreedy = f.regex("(?U)a+")
        @Assert(testRegexAllIn(ungreedy, "a") && ungreedy.size >= 1 && ungreedy.size <= 10)
        @Expect(f.regex("(?im-s)^x$"), "x")
    }

    @TestCase
    func testRegexPosixClasses(): Unit {
        let f = Faker(9009)
        let names = ["alnum", "alpha", "ascii", "blank", "cntrl", "digit", "graph", "lower", "print", "punct", "space", "upper", "word", "xdigit"]
        for (name in names) {
            let got = f.regex("[[:${name}:]]")
            @Expect(got.toRuneArray().size, 1)
        }
        for (_ in 0..20) {
            let lower = f.regex("[[:lower:]]")
            @Assert(testRegexAllIn(lower, "abcdefghijklmnopqrstuvwxyz"))
            let upper = f.regex("[[:upper:]]")
            @Assert(testRegexAllIn(upper, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"))
            let digit = f.regex("[[:digit:]]")
            @Assert(testRegexAllDigits(digit))
        }
        @Expect(f.regex("[]]"), "]")
        let notBracket = f.regex("[^]]")
        @Assert(notBracket != "]" && notBracket.toRuneArray().size == 1)
        let joined = f.regex("[\\d\\s]")
        @Assert(joined.toRuneArray().size == 1)
        for (pattern in ["[\\D]", "[\\S]", "[\\W]", "[\\w]", "[^\\d]"]) {
            let got = f.regex(pattern)
            @Assert(got.toRuneArray().size == 1)
        }
        let multi = f.regex("[a-cx-z]{200}")
        @Expect(multi.size, 200)
        @Assert(testRegexAllIn(multi, "abcxyz"))
        let digitsOrLow = f.regex("[0-1a-b]{300}")
        @Expect(digitsOrLow.size, 300)
        @Assert(testRegexAllIn(digitsOrLow, "01ab"))
    }

    @TestCase
    func testRegexClassEdges(): Unit {
        let f = Faker(9010)
        @Assert(testRegexAllIn(f.regex("[a-ca-cd]{20}"), "abcd"))
        @Assert(testRegexAllIn(f.regex("[\\x41-\\x43]{10}"), "ABC"))
        let escapedDash = f.regex("[a\\-c]{20}")
        @Assert(testRegexAllIn(escapedDash, "a-c"))
        let backspace = f.regex("[\\b]")
        @Expect(backspace.toRuneArray()[0], Rune(UInt32(8)))
        @Assert(testRegexAllIn(f.regex("[\\n\\t]"), "\n\t"))
        @Assert(testRegexIsAsciiLetter(f.regex("[\\p{L}]").toRuneArray()[0]))
        let notLetter = f.regex("[\\P{L}]")
        @Assert(!testRegexIsAsciiLetter(notLetter.toRuneArray()[0]))
        @Assert(testRegexAllIn(f.regex("(?i)[a-k]{20}"), "abcdefghijkABCDEFGHIJK"))
        @Assert(testRegexAllIn(f.regex("(?i)[A-K]{20}"), "abcdefghijkABCDEFGHIJK"))
        @Assert(testRegexAllIn(f.regex("(?i)[0-9a]{20}"), "0123456789aA"))
        let foldedNeg = f.regex("(?i)[^z]{30}")
        @Expect(foldedNeg.size, 30)
        @Assert(!foldedNeg.contains("z") && !foldedNeg.contains("Z"))
        @Expect(f.regex("[^\\x00-\\x{10FFFF}]"), "")
        let high = f.regex("[\\x{10000}-\\x{10FFFF}]")
        @Expect(high.toRuneArray().size, 1)
        @Assert(UInt32(high.toRuneArray()[0]) >= 0x10000u32 && UInt32(high.toRuneArray()[0]) <= 0x10FFFFu32)
        @Assert(f.regex("[^1]") != "1")
        let nonAscii = f.regex("[^[:ascii:]]{8}")
        @Expect(nonAscii.toRuneArray().size, 8)
        for (c in nonAscii.runes()) {
            @Assert(UInt32(c) >= 0x80u32)
        }
        let wide = f.regex("[\\x{10000}-\\x{10FFFF}]{10}")
        @Expect(wide.toRuneArray().size, 10)
        let endpoints = f.regex("[\\x{D7FF}-\\x{E000}]{8}")
        @Expect(endpoints.toRuneArray().size, 8)
        for (c in endpoints.runes()) {
            @Assert(UInt32(c) == 0xD7FFu32 || UInt32(c) == 0xE000u32)
        }
        let crossing = f.regex("[\\x{D700}-\\x{E100}]{8}")
        @Expect(crossing.toRuneArray().size, 8)
        for (c in crossing.runes()) {
            let cp = UInt32(c)
            @Assert(!(cp >= 0xD800u32 && cp <= 0xDFFFu32))
        }
    }

    @TestCase
    func testRegexRepeatRange(): Unit {
        let f = Faker(9017)
        let cases: Array<(String, Int64, Int64)> = [
            ("a{2,5}", 2, 5),
            ("a{7,14}", 7, 14),
            ("a{15,20}", 15, 20),
            ("a{0,30}", 0, 30),
            ("a{2,}", 2, 12),
            ("a{12,}", 12, 22),
            ("a{12}", 12, 12)
        ]
        for (entry in cases) {
            let pattern = entry[0]
            let minLen = entry[1]
            let maxLen = entry[2]
            var seenMin = maxLen
            var seenMax = minLen
            for (_ in 0..1500) {
                let got = f.regex(pattern)
                @Assert(testRegexAllIn(got, "a"))
                let length = got.size
                @Assert(minLen <= length && maxLen >= length)
                if (seenMin > length) {
                    seenMin = length
                }
                if (seenMax < length) {
                    seenMax = length
                }
            }
            @Expect(seenMin, minLen)
            @Expect(seenMax, maxLen)
        }
        let nonAsciiRepeat = f.regex("[^[:ascii:]]{1000}")
        @Assert(nonAsciiRepeat.toRuneArray().size == 1000)
        let highRepeat = f.regex("[\\x{10000}-\\x{10FFFF}]{1000}")
        @Assert(highRepeat.toRuneArray().size == 1000)
    }

    @TestCase
    func testRegexUnicodeProps(): Unit {
        let f = Faker(9011)
        let names = ["L", "Letter", "latin", "Lu", "Uppercase_Letter", "Ll", "Lt", "Lm", "Lo", "M", "N", "Nd", "Nl", "No", "P", "S", "Z", "Zs", "ASCII", "Greek", "Cyrillic", "Han", "Hiragana", "Katakana", "Arabic", "Hebrew", "Hangul", "Devanagari", "Thai"]
        for (name in names) {
            let got = f.regex("\\p{${name}}")
            @Expect(got.toRuneArray().size, 1)
        }
        let single = f.regex("\\pL")
        @Assert(testRegexIsAsciiLetter(single.toRuneArray()[0]))
        let greek = UInt32(f.regex("\\p{Greek}").toRuneArray()[0])
        @Assert(greek >= UInt32(0x03B1) && greek <= UInt32(0x03C9))
        let upper = f.regex("\\p{Lu}")
        @Assert(testRegexAllIn(upper, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"))
        let notLetter = f.regex("\\P{L}")
        @Assert(!testRegexIsAsciiLetter(notLetter.toRuneArray()[0]))
        let classProp = f.regex("[\\p{Lu}]")
        @Assert(testRegexAllIn(classProp, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"))
        let classMixed = f.regex("[\\p{L}\\d]")
        let mixedRune = classMixed.toRuneArray()[0]
        @Assert(testRegexIsAsciiLetter(mixedRune) || (mixedRune >= r'0' && mixedRune <= r'9'))
    }

    @TestCase
    func testRegexEscapes(): Unit {
        let f = Faker(9012)
        @Expect(f.regex("\\x41"), "A")
        @Expect(f.regex("\\x6a"), "j")
        @Expect(f.regex("\\x{4A}"), "J")
        @Expect(f.regex("\\x{1F600}"), "\u{1F600}")
        @Expect(f.regex("\\x{10FFFF}").toRuneArray().size, 1)
        @Expect(f.regex("\\101"), "A")
        @Expect(f.regex("\\777").toRuneArray().size, 1)
        @Expect(f.regex("\\0").size, 1)
        @Expect(f.regex("\\12").toRuneArray()[0], Rune(UInt32(10)))
        @Expect(f.regex("\\a\\f\\t\\n\\r\\v").toRuneArray().size, 6)
        @Expect(f.regex("\\."), ".")
        @Expect(f.regex("\\\\"), "\\")
        @Expect(f.regex("\\/"), "/")
        @Expect(f.regex("\\-"), "-")
        @Expect(f.regex("\\b"), "")
        @Expect(f.regex("\\B"), "")
        @Expect(f.regex("\\A"), "")
        @Expect(f.regex("\\z"), "")
        @Expect(f.regex("\\d\\D\\s\\S\\w\\W").toRuneArray().size, 6)
    }

    @TestCase
    func testRegexQuotedAndGroups(): Unit {
        let f = Faker(9013)
        @Expect(f.regex("\\Qa+b\\E"), "a+b")
        @Expect(f.regex("\\Q\\E"), "")
        @Expect(f.regex("\\Qab\\Ecd"), "abcd")
        @Expect(f.regex("\\Qab"), "ab")
        @Expect(f.regex("\\Qa\\E"), "a")
        @Expect(f.regex("(?P<n>ab)"), "ab")
        @Expect(f.regex("(?<n>cd)"), "cd")
        @Expect(f.regex("(?:ab)"), "ab")
        @Expect(f.regex("(a)"), "a")
        @Expect(f.regex("(?i)(?:a)"), "a")
        for (pattern in ["a*?", "a+?", "a??", "a{2}?"]) {
            let got = f.regex(pattern)
            @Assert(testRegexAllIn(got, "a") && got.size <= 10)
        }
        let nestedPattern = "((((\\w+\\s)+)+)+)+\\d{3}"
        @Assert(!testRegexNestedOk(nestedPattern, "ab"))
        @Assert(!testRegexNestedOk(nestedPattern, "abcd12x"))
        @Assert(!testRegexNestedOk(nestedPattern, "ab123"))
        @Assert(!testRegexNestedOk("unlisted", "abc"))
        @Expect(f.regex("a{"), "a{")
        @Expect(f.regex("a{b"), "a{b")
        @Expect(f.regex("a{2"), "a{2")
        @Expect(f.regex("a{2x}"), "a{2x}")
        @Expect(f.regex("a{2,x}"), "a{2,x}")
        @Expect(f.regex("a{2,3"), "a{2,3")
        @Expect(f.regex("a{2,"), "a{2,")
        @Expect(f.regex("a{,3}"), "a{,3}")
        @Expect(f.regex("(?m:^a$)"), "a")
        @Expect(f.regex("(?s:.)").toRuneArray().size, 1)
        let scopedUngreedy = f.regex("(?U:a+)")
        @Assert(testRegexAllIn(scopedUngreedy, "a") && scopedUngreedy.size >= 1 && scopedUngreedy.size <= 10)
        @Expect(f.regex("(?-i:a)"), "a")
        let scopedMixed = f.regex("(?i-s:ab)")
        @Expect(scopedMixed.size, 2)
        @Expect(f.regex("a{2,}"), "aa")
        for (_ in 0..30) {
            let got = f.regex("a{0,2}")
            @Assert(testRegexAllIn(got, "a") && got.size <= 2)
            let bounded = f.regex("a{3,5}")
            @Assert(testRegexAllIn(bounded, "a") && bounded.size >= 3 && bounded.size <= 5)
        }
    }

    @TestCase
    func testRegexInvalidPatterns(): Unit {
        let f = Faker(9014)
        let invalid = [
            ")", "(", "(ab", "(?:ab", "(?:", "(?", "(?!a)", "(?=a)", "(?P=1)",
            "(?P<n", "(?P<>a)", "(?P<n!>a)", "(?iz:a)", "(?i", "(?)", "(?i)*",
            "*", "+", "?", "a**", "a++", "a?*", "a{2}*", "a{2,1}", "a{1001}", "a{1001,}", "a{2,1001}",
            "[", "[a", "[^", "[]", "[^]", "[z-a]", "[a-\\d]", "[\\", "[[:upper]",
            "[[:bogus:]]", "\\", "\\q", "\\e", "\\Z", "\\C", "\\1", "\\18", "\\8",
            "\\x", "\\x4", "\\xZZ", "\\x{}", "\\x{12", "\\x{110000}", "\\x{D800}",
            "\\x{G}", "\\p", "\\p{}", "\\p{Unknown}", "\\p{\u{e9}}", "\\\u{e9}"
        ]
        for (pattern in invalid) {
            @Expect(f.regex(pattern), "Could not parse regex string")
        }
    }

    @TestCase
    func testRegexInternalBranches(): Unit {
        let f = Faker(9015)
        let empty: Array<(Int64, Int64)> = Array<(Int64, Int64)>()
        @Expect(mergeRanges(empty).size, 0)
        let lit = regexLiteralRune(r'e')
        @Expect(regexGenerateConcat(f, [lit], 10), "e")
        @Expect(regexGenerateRepeat(f, lit, 0, 10, 1), "e")
        let accented = regexLiteralRune(regexRune(0xE9))
        @Expect(regexGenerateAlternate(f, [accented], 0), "\u{e9}")
        var thrown = false
        try {
            let _ = regexGenerateNode(f, lit, -1)
        } catch (e: IllegalArgumentException) {
            thrown = true
            @Expect(e.message, "Length limit reached when generating output")
        }
        @Assert(thrown)
        @Expect(restoreRegexParams("x", "{regex:a}"), "x")
        @Expect(restoreRegexParams("{regex:1a", "{regex:#?"), "{regex:1a")
        @Expect(matchesRunePrefix("abc".toRuneArray(), 0, "abcd".toRuneArray()), false)
        @Expect(regexGenerateClass(f, Array<Rune>()), "")
        let emptyRanges: Array<Rune> = [r'b', r'a']
        @Expect(regexGenerateClass(f, emptyRanges), "")
    }

    @TestCase
    func testRegexLookupAndTemplate(): Unit {
        let f = Faker(9016)
        let info = testInfoOf(getFuncLookup("regex"))
        @Expect(info.display, "Regex")
        @Expect(info.params.size, 1)
        let params = newMapParams()
        params.add("str", "[a-c]{3}")
        let value = testAnyAsString(callLookupGenerate(f, info, params))
        @Expect(value.size, 3)
        @Assert(testRegexAllIn(value, "abc"))
        var thrown = 0
        try {
            callLookupGenerate(f, info, newMapParams())
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "could not find field: str")
        }
        let longPattern = f.randomStringFrom(["a"], 501)
        try {
            callLookupGenerate(f, info, testOptionalTokenParams("str", longPattern))
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "string length is too large. limit to 500 characters")
        }
        try {
            let _ = f.generate("{regex:${longPattern}}")
        } catch (e: IllegalArgumentException) {
            thrown++
            @Expect(e.message, "string length is too large. limit to 500 characters")
        }
        @Expect(thrown, 3)
        let color = f.generate("{regex:colou?r}")
        @Assert(color == "color" || color == "colour")
        let hex = f.generate("{regex:#[0-9a-f]{6}}")
        @Expect(hex.size, 7)
        @Assert(testRegexAllIn(hex[1..7], "0123456789abcdef") && hex.startsWith("#"))
    }

    @TestCase
    func testRegexTemplatePlaceholders(): Unit {
        let f = Faker(9017)
        for (_ in 0..20) {
            let abcd = f.generate("{regex:(?:ab|cd)#?}")
            @Assert(abcd == "ab" || abcd == "cd" || abcd == "ab#" || abcd == "cd#")
            let combo = f.generate("##-{regex:a?b#}-??")
            let parts = combo.split("-")
            @Expect(parts.size, 3)
            @Assert(testRegexAllDigits(parts[0]) && parts[0].size == 2)
            @Assert(parts[1] == "b#" || parts[1] == "ab#")
            @Assert(testRegexAllIn(parts[2], "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ") && parts[2].size == 2)
            let xy = f.generate("{regex:x?}{regex:y?}")
            @Assert(xy == "" || xy == "x" || xy == "y" || xy == "xy")
            @Assert(f.generate("{regex:a{2}#}") == "aa#")
        }
        let colorAgain = f.generate("{regex:colou?r}")
        @Assert(colorAgain == "color" || colorAgain == "colour")
        @Expect(f.generate("{regex:ab}"), "ab")
        for (_ in 0..20) {
            let nested = f.generate("{generate:{regex:colou?r} ## ?}")
            let parts = nested.split(" ")
            @Expect(parts.size, 3)
            @Assert(parts[0] == "color" || parts[0] == "colour")
            @Assert(testRegexAllDigits(parts[1]) && parts[1].size == 2)
            @Assert(testRegexAllIn(parts[2], "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ") && parts[2].size == 1)
        }
        let nope = f.generate("{nope:#?}")
        @Assert(nope.startsWith("{nope:") && nope.endsWith("}") && nope.size == 9)
        @Assert(testRegexAllDigits(nope[6..7]))
        @Assert(testRegexAllIn(nope[7..8], "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"))
        @Expect(f.generate("{generate:{regex:a"), "{generate:{regex:a")
        let mapText = f.generate("{map}")
        @Assert(mapText.startsWith("{") && mapText.endsWith("}"))
        addFuncLookup("t_no_gen_token", Info(display: "No Gen Token", params: [Param(field: "x", paramType: "string", defaultValue: "1")]))
        @Expect(f.generate("{t_no_gen_token}"), "{t_no_gen_token}")
        removeFuncLookup("t_no_gen_token")
        addFuncLookup("t_join_token", Info(display: "Join Token", params: [Param(field: "a", paramType: "string"), Param(field: "b", paramType: "string")], generate: Some({faker, m, info => testJoinTokenGenerate(faker, m, info)})))
        @Expect(f.generate("{t_join_token:x,y}"), "x-y-9017")
        var threw = false
        try {
            let _ = f.generate("{t_join_token:x}")
        } catch (e: IllegalArgumentException) {
            threw = true
            @Expect(e.message, "could not find field: b")
        }
        @Assert(threw)
        removeFuncLookup("t_join_token")
    }

    @TestCase
    func testMapStructure(): Unit {
        let f = Faker(9101)
        let seen = Array<Bool>(5, repeat: false)
        for (_ in 0..150) {
            let result = f.map()
            @Assert(result.size >= 1 && result.size <= 10)
            for (pair in result) {
                @Assert(pair[0].size > 0)
                let kind = testMapValueKind(pair[1])
                @Assert(kind >= 0 && kind <= 4)
                seen[kind] = true
            }
        }
        for (i in 0..5) {
            @Assert(seen[i])
        }
    }

    @TestCase
    func testMapWordHelpers(): Unit {
        let f = Faker(9102)
        @Assert(f.mapWordValue("bs").size > 0)
        @Assert(f.mapWordValue("job").size > 0)
        @Assert(f.mapWordValue("name").size > 0)
        @Assert(f.mapWordValue("address").contains(", "))
        @Assert(f.mapWordValue("lorem").size > 0)
        @Assert(f.mapWordType().size > 0)
        let slice = f.mapWordSlice()
        @Assert(slice.size >= 3 && slice.size <= 10)
        for (item in slice) {
            @Assert(item.size > 0)
        }
        let kinds = ["string", "int", "float", "slice"]
        for (kind in kinds) {
            let nested = f.mapNestedMap(kind)
            @Expect(nested.size, 1)
            for (pair in nested) {
                @Assert(testMapValueKind(pair[1]) >= 0)
            }
        }
    }

    @TestCase
    func testMapStatsAndDeterminism(): Unit {
        let f = Faker(9103)
        var big = 0
        for (_ in 0..2000) {
            if (f.map().size >= 8) {
                big++
            }
        }
        @Assert(big >= 500)
        let first = Faker(9104).map()
        let second = Faker(9104).map()
        @Expect(anyToPlainString(first), anyToPlainString(second))
        @Expect(testMapValueKind(true), -1)
    }

    @TestCase
    func testMapLookupAndFormats(): Unit {
        let f = Faker(9105)
        let info = testInfoOf(getFuncLookup("map"))
        @Expect(info.display, "Map")
        @Expect(info.params.size, 0)
        let generated = callLookupGenerate(f, info, newMapParams())
        let generatedMap = testAnyAsMap(generated)
        @Assert(generatedMap.size >= 1 && generatedMap.size <= 10)
        @Expect(testAnyAsMap("not a map").size, 0)
        let fields = [Field(name: "m", function: "map")]
        let jsonText = f.json(options: JSONOptions(jsonType: "object", fields: fields))
        @Assert(jsonText.startsWith("{\"m\":{"))
        let parsed = jsonNodeToString(jsonParse(jsonText), false, 0)
        @Assert(parsed == jsonText)
        let xmlText = f.xml(options: XMLOptions(xmlType: "single", fields: fields))
        @Assert(xmlText.startsWith("<xml><m><") && xmlText.endsWith("</m></xml>"))
        let sqlText = f.sql(SQLOptions(table: "t", count: 1, fields: fields))
        @Assert(sqlText.startsWith("INSERT INTO t (m) VALUES ('{") && sqlText.endsWith("}');"))
        let csvText = f.csv(options: CSVOptions(rowCount: 1, fields: fields))
        @Assert(csvText.startsWith("m\n\"{") && csvText.endsWith("\"\n"))
    }

    @TestCase
    func testRegexAndMapLookupMetadata(): Unit {
        let regexInfo = testInfoOf(getFuncLookup("regex"))
        @Expect(regexInfo.category, "generate")
        @Expect(regexInfo.output, "string")
        @Expect(regexInfo.contentType, "text/plain")
        @Expect(regexInfo.params[0].field, "str")
        let mapInfo = testInfoOf(getFuncLookup("map"))
        @Expect(mapInfo.category, "generate")
        @Expect(mapInfo.output, "map[string]any")
        @Expect(mapInfo.contentType, "application/json")
        @Expect(mapInfo.params.size, 0)
    }
}
