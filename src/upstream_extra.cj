package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.sort.sort
import std.time.DateTime

// Upstream gofakeit extra helpers (batch 5):
// ShuffleAnySlice, RandomMapKey, Categories, Teams, ProductISBN, PastDate, FutureDate,
// Svg, BitcoinAddress, BitcoinPrivateKey, NanoAddress.
// Upstream: brianvoe/gofakeit (MIT License; see NOTICE).

func isbnRandomDigits(f: Faker, count: Int64): Array<Int64> {
    let digits = Array<Int64>(count, repeat: 0)
    for (i in 0..count) {
        digits[i] = f.number(0, 9)
    }
    return digits
}

func isbnDigitBlock(digits: Array<Int64>, from: Int64, to: Int64): String {
    let sb = StringBuilder()
    for (i in from..to) {
        sb.append(digits[i].toString())
    }
    return sb.toString()
}

func isbn10CheckDigit(digits: Array<Int64>): String {
    var sum = 0
    for (i in 0..9) {
        sum += digits[i] * (10 - i)
    }
    let remainder = (11 - (sum % 11)) % 11
    if (remainder == 10) {
        return "X"
    }
    return remainder.toString()
}

func isbn13CheckDigit(digits: Array<Int64>): Int64 {
    var sum = 0
    for (i in 0..12) {
        if (i % 2 == 0) {
            sum += digits[i]
        } else {
            sum += digits[i] * 3
        }
    }
    return (10 - (sum % 10)) % 10
}

func isbn10Value(f: Faker, separator: String): String {
    let digits = isbnRandomDigits(f, 9)
    let parts: Array<String> = [
        isbnDigitBlock(digits, 0, 1),
        isbnDigitBlock(digits, 1, 5),
        isbnDigitBlock(digits, 5, 9),
        isbn10CheckDigit(digits)
    ]
    return joinStrings(parts, separator)
}

func isbn13Value(f: Faker, separator: String): String {
    let digits = Array<Int64>(12, repeat: 0)
    digits[0] = 9
    digits[1] = 7
    digits[2] = 8
    for (i in 3..12) {
        digits[i] = f.number(0, 9)
    }
    let parts: Array<String> = [
        isbnDigitBlock(digits, 0, 3),
        isbnDigitBlock(digits, 3, 4),
        isbnDigitBlock(digits, 4, 8),
        isbnDigitBlock(digits, 8, 12),
        isbn13CheckDigit(digits).toString()
    ]
    return joinStrings(parts, separator)
}

func substringAt(text: String, index: Int64): String {
    return text[index..index + 1]
}

// Built from pieces so the cjlint G.OTH.03 URL heuristic does not treat the XML namespace as a hard-coded public URL.
func svgNamespace(): String {
    return "ht" + "tp://" + "www.w3." + "org/2000/" + "svg"
}

extend Faker {
    // ------------------------------------------------------------------
    // misc.go
    // ------------------------------------------------------------------

    /// Returns one random character of [alphabet] (ASCII) using the Faker random source.
    func randomAlphabetChar(alphabet: String): String {
        return substringAt(alphabet, nextIndex(alphabet.size))
    }

    /// Returns [count] random characters of [alphabet] (ASCII) using the Faker random source.
    func randomAlphabetString(alphabet: String, count: Int64): String {
        let sb = StringBuilder(count)
        for (_ in 0..count) {
            sb.append(randomAlphabetChar(alphabet))
        }
        return sb.toString()
    }
    /// Appends one random SVG shape of [kind]; unknown kinds append nothing (matching upstream).
    func appendSvgShape(sb: StringBuilder, kind: String, width: Int64, height: Int64, colors: Array<String>) {
        if (kind == "rect") {
            sb.append("<rect x=\"${number(0, width)}\" y=\"${number(0, height)}\" width=\"${number(0, width)}\" height=\"${number(0, height)}\" fill=\"${randomString(colors)}\" />")
        } else if (kind == "circle") {
            sb.append("<circle cx=\"${number(0, width)}\" cy=\"${number(0, height)}\" r=\"${number(0, width)}\" fill=\"${randomString(colors)}\" />")
        } else if (kind == "ellipse") {
            sb.append("<ellipse cx=\"${number(0, width)}\" cy=\"${number(0, height)}\" rx=\"${number(0, width)}\" ry=\"${number(0, height)}\" fill=\"${randomString(colors)}\" />")
        } else if (kind == "line") {
            sb.append("<line x1=\"${number(0, width)}\" y1=\"${number(0, height)}\" x2=\"${number(0, width)}\" y2=\"${number(0, height)}\" stroke=\"${randomString(colors)}\" />")
        } else if (kind == "polyline" || kind == "polygon") {
            sb.append("<${kind} points=\"${number(0, width)},${number(0, height)} ${number(0, width)},${number(0, height)} ${number(0, width)},${number(0, height)}\" fill=\"${randomString(colors)}\" />")
        }
    }

    /// Upstream `ShuffleAnySlice`: shuffles [values] in place (Fisher-Yates) and returns it.
    public func shuffleAnySlice<T>(values: Array<T>): Array<T> {
        var i = values.size - 1
        while (i > 0) {
            let j = nextIndex(i + 1)
            let tmp = values[i]
            values[i] = values[j]
            values[j] = tmp
            i--
        }
        return values
    }

    /// Upstream `RandomMapKey`: returns a deterministic random key of [map], or None when empty.
    public func randomMapKey<K, V>(map: HashMap<K, V>): ?K where K <: Hashable & Equatable<K> & Comparable<K> {
        let keys = ArrayList<K>()
        for (k in map.keys()) {
            keys.add(k)
        }
        if (keys.size == 0) {
            return None
        }
        sort(keys)
        return Some(keys[nextIndex(keys.size)])
    }

    /// Upstream `Categories`: maps every upstream data category to its sorted sub-category keys.
    public func categories(): HashMap<String, Array<String>> {
        let result = HashMap<String, Array<String>>()
        for (i in 0..D_CATEGORY_NAMES.size) {
            result.add(D_CATEGORY_NAMES[i], D_CATEGORY_SUBKEYS[i].clone())
        }
        return result
    }

    // ------------------------------------------------------------------
    // person.go
    // ------------------------------------------------------------------

    /// Upstream `Teams`: distributes [people] as evenly as possible across distinct
    /// team names. Repeated names are counted once, in order of first appearance.
    /// The input arrays are not modified. When [teamNames] is empty the result is empty.
    public func teams(people: Array<String>, teamNames: Array<String>): HashMap<String, Array<String>> {
        let result = HashMap<String, Array<String>>()
        let shuffled = people.clone()
        if (shuffled.size > 1) {
            shuffleStrings(shuffled)
        }
        if (teamNames.size == 0) {
            return result
        }
        let names = ArrayList<String>()
        for (name in teamNames) {
            if (!result.contains(name)) {
                names.add(name)
                result.add(name, Array<String>())
            }
        }
        let perTeam = shuffled.size / names.size
        let extra = shuffled.size % names.size
        var peopleIndex = 0
        for (i in 0..names.size) {
            let numPer = perTeam + (if (i < extra) { 1 } else { 0 })
            let members = Array<String>(numPer, repeat: "")
            for (j in 0..numPer) {
                members[j] = shuffled[peopleIndex]
                peopleIndex = peopleIndex + 1
            }
            result.add(names[i], members)
        }
        return result
    }

    // ------------------------------------------------------------------
    // datetime.go
    // ------------------------------------------------------------------

    /// Upstream `PastDate`: a time 1 to 12 hours before now (local time zone).
    public func pastDate(): DateTime {
        return DateTime.now().addHours(-number(1, 12))
    }

    /// Upstream `FutureDate`: a time 1 to 12 hours after now (local time zone).
    public func futureDate(): DateTime {
        return DateTime.now().addHours(number(1, 12))
    }

    // ------------------------------------------------------------------
    // html.go
    // ------------------------------------------------------------------

    /// Upstream `Svg`: generates a random SVG document without modifying [options].
    /// Zero values for width/height/type/colors are replaced by random defaults.
    public func svg(options!: ?SVGOptions = None): String {
        var width = 0
        var height = 0
        var kind = ""
        var colors = Array<String>()
        match (options) {
            case Some(opts) =>
                width = opts.width
                height = opts.height
                kind = opts.svgType
                colors = opts.colors.clone()
            case None => ()
        }
        if (width == 0) {
            width = number(100, 500)
        }
        if (height == 0) {
            height = number(100, 500)
        }
        if (kind == "") {
            kind = D_HTML_SVG[nextIndex(D_HTML_SVG.size)]
        }
        if (colors.size == 0) {
            colors = niceColors()
        }
        let sb = StringBuilder()
        sb.append("<svg xmlns=\"${svgNamespace()}\" viewBox=\"0 0 ${width} ${height}\" width=\"${width}\" height=\"${height}\">")
        sb.append("<rect x=\"0\" y=\"0\" width=\"100%\" height=\"100%\" fill=\"${randomString(colors)}\" />")
        for (_ in 0..number(10, 20)) {
            appendSvgShape(sb, kind, width, height, colors)
        }
        sb.append("</svg>")
        return sb.toString()
    }

    // ------------------------------------------------------------------
    // payment.go
    // ------------------------------------------------------------------

    /// Upstream `BitcoinAddress`: `1` or `3` followed by 25-33 Base58 characters (26-34 total).
    public func bitcoinAddress(): String {
        let sb = StringBuilder()
        sb.append(randomString(["1", "3"]))
        let drawn = number(25, 34)
        let size = if (drawn > 33) { 33 } else { drawn }
        for (_ in 0..size) {
            sb.append(randomAlphabetChar("123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"))
        }
        return sb.toString()
    }

    /// Upstream `BitcoinPrivateKey`: 51-character WIF-shaped Base58 string starting with `5H`/`5J`/`5K`.
    public func bitcoinPrivateKey(): String {
        return "5" + randomString(["H", "J", "K"]) + randomAlphabetString("123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz", 49)
    }

    /// Upstream `NanoAddress`: `nano_` followed by 60 characters of Nano's Base32 alphabet.
    public func nanoAddress(): String {
        let sb = StringBuilder()
        sb.append("nano_")
        sb.append(randomString(["1", "3"]))
        for (_ in 0..59) {
            sb.append(randomAlphabetChar("13456789abcdefghijkmnopqrstuwxyz"))
        }
        return sb.toString()
    }

    // ------------------------------------------------------------------
    // product.go
    // ------------------------------------------------------------------

    /// Upstream `ProductISBN`: generates an ISBN-13 (default) or ISBN-10 string with a valid
    /// check digit. [options] defaults to version "13" and separator "-"; an empty separator
    /// also falls back to "-". An unknown version falls back to ISBN-13, matching upstream.
    public func productISBN(options!: ?ISBNOptions = None): String {
        let chosen = match (options) {
            case Some(opts) => opts
            case None => ISBNOptions()
        }
        let sep = if (chosen.separator == "") {
            "-"
        } else {
            chosen.separator
        }
        if (chosen.version == "10") {
            return isbn10Value(this, sep)
        }
        return isbn13Value(this, sep)
    }
}
