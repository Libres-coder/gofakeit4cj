package gofakeit4cj.test

import gofakeit4cj.*

import std.collection.HashMap
import std.convert.Parsable
import std.time.DateTime
import std.unittest.*
import std.unittest.testmacro.*

// Coverage and behaviour tests for upstream_extra.cj
// (ShuffleAnySlice, RandomMapKey, Categories, Teams, ProductISBN).

func testIsbn10Valid(code: String): Bool {
    let parts = code.split("-")
    if (parts.size != 4) {
        return false
    }
    let digits = parts[0] + parts[1] + parts[2]
    if (digits.size != 9) {
        return false
    }
    var sum = 0
    for (i in 0..9) {
        let d = Int64.parse(digits[i..i + 1])
        sum += d * (10 - i)
    }
    var check = 0
    let last = parts[3]
    if (last == "X") {
        check = 10
    } else {
        check = Int64.parse(last)
    }
    return (sum + check) % 11 == 0
}

func testIsbn13Valid(code: String): Bool {
    let parts = code.split("-")
    if (parts.size != 5) {
        return false
    }
    let digits = parts[0] + parts[1] + parts[2] + parts[3] + parts[4]
    if (digits.size != 13) {
        return false
    }
    var sum = 0
    for (i in 0..12) {
        let d = Int64.parse(digits[i..i + 1])
        if (i % 2 == 0) {
            sum += d
        } else {
            sum += d * 3
        }
    }
    let checkDigit = Int64.parse(digits[12..13])
    return (sum + checkDigit) % 10 == 0
}

func testAllInAlphabet(text: String, alphabet: String): Bool {
    for (i in 0..text.size) {
        if (!alphabet.contains(text[i..i + 1])) {
            return false
        }
    }
    return true
}

func testKeyOrEmpty(value: ?String): String {
    return match (value) {
        case Some(k) => k
        case None => ""
    }
}

func testKeyOrZero(value: ?Int64): Int64 {
    return match (value) {
        case Some(k) => k
        case None => 0
    }
}

func testTeamOf(result: HashMap<String, Array<String>>, team: String): Array<String> {
    return match (result.get(team)) {
        case Some(v) => v
        case None => Array<String>()
    }
}

@Test
class UpstreamExtraTest {
    @TestCase
    func testShuffleAnySlice(): Unit {
        let f = Faker(7001)
        let empty = Array<String>()
        @Expect(f.shuffleAnySlice(empty).size, 0)
        let single = ["only"]
        @Expect(f.shuffleAnySlice(single)[0], "only")

        let nums = Array<Int64>(10, repeat: 0)
        for (i in 0..10) {
            nums[i] = i
        }
        let out = f.shuffleAnySlice(nums)
        @Expect(out.size, 10)
        var total = 0
        let seen = Array<Bool>(10, repeat: false)
        for (v in out) {
            total += v
            seen[v] = true
        }
        @Expect(total, 45)
        for (b in seen) {
            @Assert(b)
        }

        let a = Faker(7002)
        let b = Faker(7002)
        let wordsA = ["alpha", "beta", "gamma", "delta", "epsilon", "zeta"]
        let wordsB = ["alpha", "beta", "gamma", "delta", "epsilon", "zeta"]
        @Expect(a.shuffleAnySlice(wordsA), b.shuffleAnySlice(wordsB))
    }

    @TestCase
    func testCategories(): Unit {
        let f = Faker(7003)
        let cats = f.categories()
        @Expect(cats.size, 34)
        @Assert(cats.contains("person"))
        @Assert(cats.contains("address"))
        let personKeys = testTeamOf(cats, "person")
        @Expect(personKeys.size, 10)
        @Expect(personKeys[0], "bio")
        @Expect(testTeamOf(cats, "address")[0], "city")
        // Returned arrays are defensive copies of the package data tables.
        personKeys[0] = "mutated"
        @Expect(testTeamOf(f.categories(), "person")[0], "bio")
    }

    @TestCase
    func testRandomMapKey(): Unit {
        let f = Faker(7004)
        let map = HashMap<String, Int64>()
        map.add("alpha", 1)
        map.add("beta", 2)
        map.add("gamma", 3)
        map.add("delta", 4)
        let k1 = f.randomMapKey(map)
        let k2 = Faker(7004).randomMapKey(map)
        @Assert(k1.isSome())
        @Assert(k1 == k2)
        @Assert(map.contains(testKeyOrEmpty(k1)))

        let numMap = HashMap<Int64, String>()
        numMap.add(3, "c")
        numMap.add(1, "a")
        numMap.add(2, "b")
        let n1 = f.randomMapKey(numMap)
        let n2 = Faker(7004).randomMapKey(numMap)
        @Assert(n1.isSome())
        @Assert(n1 == n2)
        @Assert(numMap.contains(testKeyOrZero(n1)))

        let single = HashMap<String, Int64>()
        single.add("only", 7)
        @Expect(f.randomMapKey(single), Some("only"))

        let empty = HashMap<String, Int64>()
        let noneKey = f.randomMapKey(empty)
        @Assert(noneKey.isNone())
        @Expect(testKeyOrEmpty(noneKey), "")
        let emptyNum = HashMap<Int64, String>()
        let noneNum = f.randomMapKey(emptyNum)
        @Expect(testKeyOrZero(noneNum), 0)
    }

    @TestCase
    func testTeams(): Unit {
        let f = Faker(7005)
        let people = ["Alice", "Bob", "Cara", "Dan", "Eve"]
        let original = "Alice,Bob,Cara,Dan,Eve"
        let result = f.teams(people, ["red", "blue"])
        @Expect(result.size, 2)
        @Expect(testTeamOf(result, "red").size, 3)
        @Expect(testTeamOf(result, "blue").size, 2)
        let present = HashMap<String, Int64>()
        for (team in ["red", "blue"]) {
            for (p in testTeamOf(result, team)) {
                @Assert(!present.contains(p))
                present.add(p, 1)
            }
        }
        @Expect(present.size, 5)
        for (p in people) {
            @Assert(present.contains(p))
        }
        // The caller's array is never mutated.
        @Expect(joinStrings(people, ","), original)

        // Empty teams -> empty map.
        @Expect(f.teams(people, Array<String>()).size, 0)

        // Repeated team names count once, keep their first position, and do not drop people.
        let names = ["red", "blue", "red"]
        let namesBefore = "red,blue,red"
        let f2 = Faker(7006)
        let repeated = f2.teams(people, names)
        let expected = Faker(7006).teams(people, ["red", "blue"])
        @Expect(repeated.size, 2)
        @Expect(testTeamOf(repeated, "red").size, testTeamOf(expected, "red").size)
        @Expect(testTeamOf(repeated, "blue").size, testTeamOf(expected, "blue").size)
        @Expect(testTeamOf(repeated, "red")[0], testTeamOf(expected, "red")[0])
        @Expect(testTeamOf(repeated, "blue")[0], testTeamOf(expected, "blue")[0])
        @Expect(joinStrings(names, ","), namesBefore)
        let allSame = f.teams(people, ["only", "only"])
        @Expect(allSame.size, 1)
        @Expect(testTeamOf(allSame, "only").size, 5)

        // Single person, fewer people than teams, and empty people.
        let single = f.teams(["Solo"], ["t1", "t2", "t3"])
        @Expect(single.size, 3)
        @Expect(testTeamOf(single, "t1").size, 1)
        @Expect(testTeamOf(single, "t2").size, 0)
        @Expect(testTeamOf(single, "t3").size, 0)

        let nobody = f.teams(Array<String>(), ["a", "b"])
        @Expect(testTeamOf(nobody, "a").size, 0)
        @Expect(testTeamOf(nobody, "b").size, 0)
        // A team name that was never inserted resolves to an empty array.
        @Expect(testTeamOf(nobody, "missing").size, 0)
    }

    @TestCase
    func testPastAndFutureDate(): Unit {
        let f = Faker(7007)
        let t0 = DateTime.now()
        let past = f.pastDate()
        let t1 = DateTime.now()
        @Assert(past <= t1)
        @Assert(past >= t0.addHours(-12))
        @Assert(past <= t1.addHours(-1))
        let t2 = DateTime.now()
        let future = f.futureDate()
        let t3 = DateTime.now()
        @Assert(future >= t2)
        @Assert(future >= t2.addHours(1))
        @Assert(future <= t3.addHours(12))
    }

    @TestCase
    func testSvgAndPaymentAddresses(): Unit {
        let f = Faker(7008)
        for (_ in 0..100) {
            let addr = f.bitcoinAddress()
            @Assert(addr.size >= 26 && addr.size <= 34)
            @Assert(addr.startsWith("1") || addr.startsWith("3"))
            @Assert(testAllInAlphabet(addr[1..addr.size], "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"))
            let key = f.bitcoinPrivateKey()
            @Expect(key.size, 51)
            @Assert(key.startsWith("5"))
            let second = key[1..2]
            @Assert(second == "H" || second == "J" || second == "K")
            @Assert(testAllInAlphabet(key[2..key.size], "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"))
            let nanoAddr = f.nanoAddress()
            @Expect(nanoAddr.size, 65)
            @Assert(nanoAddr.startsWith("nano_"))
            let first = nanoAddr[5..6]
            @Assert(first == "1" || first == "3")
            @Assert(testAllInAlphabet(nanoAddr[6..nanoAddr.size], "13456789abcdefghijkmnopqrstuwxyz"))
        }
        let def = f.svg()
        @Assert(def.startsWith("<svg xmlns=\""))
        @Assert(def.contains("viewBox=\"0 0 "))
        @Assert(def.contains("</svg>"))
        @Assert(!testAllInAlphabet("0OIl", "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"))
        let empty = f.svg(options: Some(SVGOptions()))
        @Assert(empty.contains("</svg>"))
        let kinds = ["rect", "circle", "ellipse", "line", "polyline", "polygon"]
        for (kind in kinds) {
            let doc = f.svg(options: Some(SVGOptions(width: 300, height: 200, svgType: kind, colors: ["#112233", "#445566"])))
            @Assert(doc.contains("width=\"300\" height=\"200\""))
            @Assert(doc.contains("<${kind} "))
            @Assert(doc.contains("</svg>"))
        }
        let rectDoc = f.svg(options: Some(SVGOptions(width: 300, svgType: "rect", colors: ["#112233"])))
        @Assert(rectDoc.contains("fill=\"#112233\""))
        let unknown = f.svg(options: Some(SVGOptions(width: 300, height: 200, svgType: "hexagon", colors: ["#112233"])))
        @Assert(unknown.contains("</svg>"))
        @Assert(!unknown.contains("<circle "))
        @Assert(!unknown.contains("<ellipse "))
        @Assert(!unknown.contains("<line "))
    }

    @TestCase
    func testProductISBN(): Unit {
        let f = Faker(7006)
        for (_ in 0..40) {
            let code13 = f.productISBN()
            @Assert(testIsbn13Valid(code13))
            @Assert(code13.startsWith("978-"))
        }
        for (_ in 0..40) {
            let code10 = f.productISBN(options: Some(ISBNOptions(version: "10")))
            @Assert(testIsbn10Valid(code10))
        }
        // Custom separator and default separator fallback for empty string.
        let spaced = f.productISBN(options: Some(ISBNOptions(version: "13", separator: " ")))
        @Assert(spaced.split(" ").size == 5)
        let emptySep = f.productISBN(options: Some(ISBNOptions(version: "13", separator: "")))
        @Assert(testIsbn13Valid(emptySep))
        // Unknown version falls back to ISBN-13 (with the same separator).
        let fallback = f.productISBN(options: Some(ISBNOptions(version: "99", separator: ".")))
        let fbParts = fallback.split(".")
        @Expect(fbParts.size, 5)
        @Expect(fbParts[0], "978")
        // Constructor defaults and explicit ISBNOptions() both behave as version 13.
        let explicit = f.productISBN(options: Some(ISBNOptions()))
        @Assert(testIsbn13Valid(explicit))
        // Invalid-format negative checks keep the validators honest.
        @Assert(!testIsbn10Valid("0-0000-0000-1"))
        @Assert(!testIsbn10Valid("bad"))
        @Assert(!testIsbn10Valid("0-000-0000-0"))
        @Assert(!testIsbn13Valid("978-0-0000-0000-0"))
        @Assert(!testIsbn13Valid("bad"))
        @Assert(!testIsbn13Valid("978-0-0000-000-0"))
    }
}
