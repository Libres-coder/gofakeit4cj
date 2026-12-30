package gofakeit4cj

import std.collection.ArrayList
import std.convert.Parsable

// Template engine + template-driven and remaining logic functions ported from
// gofakeit (MIT License; see NOTICE). The token resolver covers every `{token}`
// name that appears in the upstream data tables.

/// Left-pads [value] with zeros to 3 digits.
func pad3(value: Int64): String {
    if (value < 0) {
        return value.toString()
    }
    if (value < 10) {
        return "00${value}"
    }
    if (value < 100) {
        return "0${value}"
    }
    return value.toString()
}

/// Lower-cases ASCII text and capitalises the first letter of every sentence.
func sentenceCase(text: String): String {
    let lower = asciiLower(text)
    let sb = StringBuilder(lower.size)
    var capNext = true
    for (c in lower.runes()) {
        if (c == r'.' || c == r'!' || c == r'?') {
            capNext = true
            sb.append(c)
        } else if (c == r' ') {
            sb.append(c)
        } else {
            if (capNext && c >= r'a' && c <= r'z') {
                sb.append(Rune(UInt32(c) - 32u32))
            } else {
                sb.append(c)
            }
            capNext = false
        }
    }
    return sb.toString()
}

/// Joins string array [items] with [separator].
func joinStrings(items: Array<String>, separator: String): String {
    let sb = StringBuilder()
    for (i in 0..items.size) {
        if (i > 0) {
            sb.append(separator)
        }
        sb.append(items[i])
    }
    return sb.toString()
}

extend Faker {
    // ------------------------------------------------------------------
    // Template engine (`Generate`)
    // ------------------------------------------------------------------

    /// Replaces `{token}` placeholders only (keeps `#` and `?` untouched).
    func generateFuncsOnly(dataVal: String): String {
        let runes = dataVal.toRuneArray()
        let sb = StringBuilder()
        var i = 0
        while (i < runes.size) {
            if (runes[i] != r'{') {
                sb.append(runes[i])
                i++
                continue
            }
            let close = closingBraceAt(runes, i)
            if (close < 0) {
                sb.append(runesToString(runes, i, runes.size))
                break
            }
            let inner = runesToString(runes, i + 1, close)
            var colon = -1
            var k = i + 1
            while (k < close) {
                if (runes[k] == r':') {
                    colon = k
                    break
                }
                k++
            }
            var name = inner
            var params = ""
            if (colon >= 0) {
                name = runesToString(runes, i + 1, colon)
                params = runesToString(runes, colon + 1, close)
            }
            let resolved = resolveLookupToken(this, name, params)
            match (resolved) {
                case Some(value) => sb.append(value)
                case None => sb.append("{${inner}}")
            }
            i = close + 1
        }
        return sb.toString()
    }

    /// Upstream `Generate`: replaces `#` with digits, `?` with letters and `{token}` with generated values.
    public func generate(dataVal: String): String {
        let replaced = replaceWithNumbersAndLetters(this, dataVal)
        let restored = restoreRegexParams(replaced, dataVal)
        return generateFuncsOnly(restored)
    }

    // ------------------------------------------------------------------
    // emoji.go
    // ------------------------------------------------------------------

    /// Upstream `Emoji`: random emoji from the 19 allowed subgroups.
    public func emoji(): String {
        let groups: Array<Array<String>> = [
            D_EMOJI_ANIMAL, D_EMOJI_CLOTHING, D_EMOJI_COSTUME, D_EMOJI_ELECTRONICS, D_EMOJI_FACE,
            D_EMOJI_FLAG, D_EMOJI_FOOD, D_EMOJI_GAME, D_EMOJI_GESTURE, D_EMOJI_HAND,
            D_EMOJI_JOB, D_EMOJI_LANDMARK, D_EMOJI_MUSIC, D_EMOJI_PERSON, D_EMOJI_PLANT,
            D_EMOJI_SPORT, D_EMOJI_TOOLS, D_EMOJI_VEHICLE, D_EMOJI_WEATHER
        ]
        let group = groups[nextIndex(groups.size)]
        return group[nextIndex(group.size)]
    }

    /// Upstream `EmojiSentence`: random emoji sentence template with tokens filled.
    public func emojiSentence(): String {
        return generateFuncsOnly(D_EMOJI_SENTENCE[nextIndex(D_EMOJI_SENTENCE.size)])
    }

    // ------------------------------------------------------------------
    // error.go
    // ------------------------------------------------------------------

    /// Upstream `Error`: random generic error message.
    public func error(): String {
        return generate(D_ERROR_GENERIC[nextIndex(D_ERROR_GENERIC.size)])
    }

    /// Upstream `ErrorObject`: random object-related error message.
    public func errorObject(): String {
        return generate(D_ERROR_OBJECT[nextIndex(D_ERROR_OBJECT.size)])
    }

    /// Upstream `ErrorDatabase`: random database error message.
    public func errorDatabase(): String {
        return generate(D_ERROR_DATABASE[nextIndex(D_ERROR_DATABASE.size)])
    }

    /// Upstream `ErrorGRPC`: random gRPC error message.
    public func errorGRPC(): String {
        return generate(D_ERROR_GRPC[nextIndex(D_ERROR_GRPC.size)])
    }

    /// Upstream `ErrorHTTP`: random HTTP error message.
    public func errorHTTP(): String {
        return generate(D_ERROR_HTTP[nextIndex(D_ERROR_HTTP.size)])
    }

    /// Upstream `ErrorHTTPClient`: random HTTP client error message.
    public func errorHTTPClient(): String {
        return generate(D_ERROR_HTTP_CLIENT[nextIndex(D_ERROR_HTTP_CLIENT.size)])
    }

    /// Upstream `ErrorHTTPServer`: random HTTP server error message.
    public func errorHTTPServer(): String {
        return generate(D_ERROR_HTTP_SERVER[nextIndex(D_ERROR_HTTP_SERVER.size)])
    }

    /// Upstream `ErrorRuntime`: random runtime error message.
    public func errorRuntime(): String {
        return generate(D_ERROR_RUNTIME[nextIndex(D_ERROR_RUNTIME.size)])
    }

    /// Upstream `ErrorValidation`: random validation error message.
    public func errorValidation(): String {
        return generate(D_ERROR_VALIDATION[nextIndex(D_ERROR_VALIDATION.size)])
    }

    // ------------------------------------------------------------------
    // hacker.go / hipster.go / company.go / text.go / internet.go templates
    // ------------------------------------------------------------------

    /// Upstream `HackerPhrase`: random hacker phrase with tokens filled and first letter capitalised.
    public func hackerPhrase(): String {
        return capitalize(generate(D_HACKER_PHRASE[nextIndex(D_HACKER_PHRASE.size)]))
    }

    /// Upstream `HipsterSentence`: random hipster sentence with tokens filled and first letter capitalised.
    public func hipsterSentence(): String {
        return capitalize(generate(D_HIPSTER_SENTENCE[nextIndex(D_HIPSTER_SENTENCE.size)]))
    }

    /// Upstream `HipsterParagraph`: 2-5 hipster sentences joined by spaces.
    public func hipsterParagraph(): String {
        let count = number(2, 5)
        let sb = StringBuilder()
        for (i in 0..count) {
            if (i > 0) {
                sb.append(" ")
            }
            sb.append(hipsterSentence())
        }
        return sb.toString()
    }

    /// Upstream `Slogan`: mad-libs slogan from the company slogan templates.
    public func slogan(): String {
        return sentenceCase(generate(D_COMPANY_SLOGAN[nextIndex(D_COMPANY_SLOGAN.size)]))
    }

    /// Upstream `Comment`: random lorem-style comment (about 1/6 chance of a leading capital).
    public func comment(): String {
        let result = generate(D_TEXT_COMMENT[nextIndex(D_TEXT_COMMENT.size)])
        if (pickByWeights([5.0, 1.0]) == 1) {
            return capitalize(result)
        }
        return result
    }

    /// Upstream `APIUserAgent`: API-style user agent template with tokens filled.
    public func apiUserAgent(): String {
        return generate(D_INTERNET_API[nextIndex(D_INTERNET_API.size)])
    }

    // ------------------------------------------------------------------
    // product.go
    // ------------------------------------------------------------------

    /// Upstream `ProductAudience`: one or two distinct target audiences.
    public func productAudience(): Array<String> {
        let result = ArrayList<String>()
        let count = number(1, 2)
        var produced = 0
        while (produced < count) {
            let candidate = D_PRODUCT_TARGET_AUDIENCE[nextIndex(D_PRODUCT_TARGET_AUDIENCE.size)]
            var exists = false
            for (x in result) {
                if (x == candidate) {
                    exists = true
                }
            }
            if (!exists) {
                result.add(candidate)
                produced++
            }
        }
        return result.toArray()
    }

    /// Upstream `ProductDescription`: product description template with audience and tokens filled.
    public func productDescription(): String {
        var desc = D_PRODUCT_DESCRIPTION[nextIndex(D_PRODUCT_DESCRIPTION.size)]
        let audience = joinStrings(productAudience(), " and ")
        desc = desc.replace("{productaudience}", audience)
        return generate(desc)
    }

    /// Upstream `ProductUPC`: 12-digit UPC-A code with a valid check digit.
    public func productUPC(): String {
        let sb = StringBuilder(11)
        sb.append("0")
        for (_ in 0..10) {
            sb.append(Rune(UInt32(48) + UInt32(rng.nextInt64(10))))
        }
        let base = sb.toString()
        var sum = 0
        for (i in 0..11) {
            var digit = Int64.parse(base[i..i + 1])
            if (i % 2 == 0) {
                digit = digit * 3
            }
            sum = sum + digit
        }
        let check = (10 - (sum % 10)) % 10
        return "${base}${check}"
    }

    // ------------------------------------------------------------------
    // app.go
    // ------------------------------------------------------------------

    /// Upstream `AppName`: compound application name built from word generators.
    public func appName(): String {
        let kind = number(1, 3)
        var value = ""
        if (kind == 1) {
            value = "${noun()}${verb()}"
        } else if (kind == 2) {
            value = "${color()}${noun()}"
        } else {
            value = "${animal()}${verb()}"
        }
        return capitalize(value)
    }

    /// Upstream `AppVersion`: semantic version string "x.y.z".
    public func appVersion(): String {
        return "${number(1, 5)}.${number(1, 20)}.${number(1, 20)}"
    }

    /// Upstream `AppAuthor`: person name or company name.
    public func appAuthor(): String {
        if (bool()) {
            return name()
        }
        return company()
    }

    // ------------------------------------------------------------------
    // person.go
    // ------------------------------------------------------------------

    /// Upstream `Age`: random age between 0 and 100.
    public func age(): Int64 {
        return number(0, 100)
    }

    /// Upstream `SSN`: US-style 9-digit social security number (001-01-0001 format without dashes).
    public func ssn(): String {
        var area = number(1, 898)
        if (area >= 666) {
            area++
        }
        return "${pad3(area)}${pad2(number(1, 99))}${pad4(number(1, 9999))}"
    }

    /// Upstream `EIN`: employer identification number "XX-XXXXXXX".
    public func ein(): String {
        let prefixes: Array<String> = [
            "01", "02", "03", "04", "05", "06",
            "10", "11", "12", "13", "14", "15", "16",
            "20", "21", "22", "23", "24", "25", "26", "27",
            "30", "31", "32", "33", "34", "35", "36", "37", "38", "39",
            "40", "41", "42", "43", "44", "45", "46", "47", "48",
            "50", "51", "52", "53", "54", "55", "56", "57", "58", "59",
            "60", "61", "62", "63", "64", "65", "66", "67", "68",
            "71", "72", "73", "74", "75", "76", "77",
            "80", "81", "82", "83", "84", "85", "86", "87", "88",
            "90", "91", "92", "93", "94", "95", "98", "99"
        ]
        return "${prefixes[nextIndex(prefixes.size)]}-${digitN(7)}"
    }

    /// Upstream `Gender`: "male" or "female".
    public func gender(): String {
        if (bool()) {
            return "male"
        }
        return "female"
    }

    /// Upstream `SocialMedia`: random social media profile template with tokens filled.
    public func socialMedia(): String {
        return generate(D_PERSON_SOCIAL_MEDIA[nextIndex(D_PERSON_SOCIAL_MEDIA.size)])
    }

    /// Upstream `Bio`: random person bio template with tokens filled.
    public func bio(): String {
        return generate(D_PERSON_BIO[nextIndex(D_PERSON_BIO.size)])
    }

    // ------------------------------------------------------------------
    // payment.go
    // ------------------------------------------------------------------

    /// Upstream `Price`: random price in [min, max) rounded down to cents.
    ///
    /// @throws IllegalArgumentException when min > max
    public func price(min: Float64, max: Float64): Float64 {
        let value = float64Range(min, max) * 100.0 + 1.0e-9
        return Float64(Int64(value)) / 100.0
    }

    /// Upstream `AchRouting`: 9-digit ABA routing number with a valid check digit.
    public func achRouting(): String {
        let n = int64Below(37)
        var symbol = 80
        if (n < 12) {
            symbol = Int64(n) + 1
        } else if (n < 24) {
            symbol = n - 12 + 21
        } else if (n < 36) {
            symbol = n - 24 + 61
        }
        let digits = "${pad2(symbol)}${numerify("######")}"
        let weights: Array<Int64> = [3, 7, 1, 3, 7, 1, 3, 7]
        var sum = 0
        for (i in 0..8) {
            sum = sum + weights[i] * Int64.parse(digits[i..i + 1])
        }
        let check = (10 - (sum % 10)) % 10
        return "${digits}${check}"
    }

    /// Upstream `AchAccount`: random 12-digit ACH account number.
    public func achAccount(): String {
        return digitN(12)
    }

    // ------------------------------------------------------------------
    // finance.go
    // ------------------------------------------------------------------

    func cusipChecksum(base: String): String {
        var sum = 0
        for (i in 0..base.size) {
            let ch = base[i..i + 1]
            var v = 0
            // decode ASCII value of the single-character slice
            var code = 0
            for (r in ch.runes()) {
                code = Int64(UInt32(r))
            }
            if (code >= 48 && code <= 57) {
                v = code - 48
            } else if (code >= 65 && code <= 90) {
                v = code - 65 + 10
            }
            if (i % 2 != 0) {
                v = v * 2
            }
            sum = sum + v / 10 + v % 10
        }
        return ((10 - (sum % 10)) % 10).toString()
    }

    /// Upstream `Cusip`: 9-character CUSIP identifier with a valid check digit.
    public func cusip(): String {
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        let sb = StringBuilder(8)
        for (_ in 0..8) {
            let idx = nextIndex(36)
            sb.append(alphabet[idx..idx + 1])
        }
        let base = sb.toString()
        return "${base}${cusipChecksum(base)}"
    }

    func isinChecksum(value: String): String {
        let digits = ArrayList<Int64>()
        for (r in value.runes()) {
            let code = Int64(UInt32(r))
            if (code >= 65 && code <= 90) {
                let letterVal = code - 55
                digits.add(letterVal / 10)
                digits.add(letterVal % 10)
            } else if (code >= 48 && code <= 57) {
                digits.add(code - 48)
            }
        }
        var plainSum = 0
        var doubledSum = 0
        for (i in 0..digits.size) {
            let d = digits[i]
            if ((digits.size - 1 - i) % 2 == 0) {
                var elem = 2 * d
                if (elem > 9) {
                    elem = (elem % 10) + (elem / 10)
                }
                doubledSum = doubledSum + elem
            } else {
                plainSum = plainSum + d
            }
        }
        return ((10 - (plainSum + doubledSum) % 10) % 10).toString()
    }

    /// Upstream `Isin`: 12-character ISIN built from a country abbreviation and a CUSIP.
    public func isin(): String {
        let countryCode = countryAbr()
        let nsin = cusip()
        let body = "${countryCode}${nsin}"
        return "${body}${isinChecksum(body)}"
    }

    // ------------------------------------------------------------------
    // weighted.go
    // ------------------------------------------------------------------

    /// Upstream `Weighted`: picks one option proportionally to its weight.
    ///
    /// @throws IllegalArgumentException when options/weights are empty, lengths differ, or weights sum to <= 0
    public func weighted<T>(options: Array<T>, weights: Array<Float64>): T {
        if (options.size == 0) {
            throw IllegalArgumentException("didnt pass options")
        }
        if (options.size == 1) {
            return options[0]
        }
        if (weights.size == 0) {
            throw IllegalArgumentException("didnt pass weights")
        }
        if (options.size != weights.size) {
            throw IllegalArgumentException("options and weights need to be the same length")
        }
        var total = 0.0
        for (w in weights) {
            total = total + w
        }
        if (total <= 0.0) {
            throw IllegalArgumentException("weights need to add up to more than 0")
        }
        let roll = rng.nextFloat64() * total
        var acc = 0.0
        for (i in 0..options.size - 1) {
            acc = acc + weights[i]
            if (acc > roll) {
                return options[i]
            }
        }
        return options[options.size - 1]
    }
}

/// Builds a string from rune array slice [from, to).
func runesToString(runes: Array<Rune>, from: Int64, to: Int64): String {
    let sb = StringBuilder()
    for (i in from..to) {
        sb.append(runes[i])
    }
    return sb.toString()
}

/// Returns the index of the brace matching the `{` at [start], or -1.
func closingBraceAt(runes: Array<Rune>, start: Int64): Int64 {
    var depth = 0
    for (i in start..runes.size) {
        if (runes[i] == r'{') {
            depth++
        } else if (runes[i] == r'}') {
            depth--
            if (depth == 0) {
                return i
            }
        }
    }
    return -1
}

func matchesRunePrefix(runes: Array<Rune>, at: Int64, prefix: Array<Rune>): Bool {
    if (at + prefix.size > runes.size) {
        return false
    }
    for (i in 0..prefix.size) {
        if (runes[at + i] != prefix[i]) {
            return false
        }
    }
    return true
}

func replaceWithNumbersAndLetters(f: Faker, dataVal: String): String {
    let sb = StringBuilder()
    for (c in dataVal.runes()) {
        if (c == r'#') {
            sb.append(Rune(UInt32(48) + UInt32(f.nextIndex(10))))
        } else if (c == r'?') {
            sb.append(Rune(UInt32(97) + UInt32(f.nextIndex(26))))
        } else {
            sb.append(c)
        }
    }
    return sb.toString()
}

/// Puts back `#` and `?` inside `{regex:...}` placeholders; they are part of the pattern.
func restoreRegexParams(replaced: String, original: String): String {
    if (replaced == original || !original.contains("{regex:")) {
        return replaced
    }
    let repl = replaced.toRuneArray()
    let orig = original.toRuneArray()
    if (repl.size != orig.size) {
        return replaced
    }
    let sb = StringBuilder()
    let prefix = "{regex:".toRuneArray()
    var last = 0
    var i = 0
    while (i < orig.size) {
        if (matchesRunePrefix(orig, i, prefix)) {
            let end = closingBraceAt(orig, i)
            if (end < 0) {
                break
            }
            for (k in last..i) {
                sb.append(repl[k])
            }
            for (k in i..=end) {
                sb.append(orig[k])
            }
            last = end + 1
            i = end + 1
        } else {
            i++
        }
    }
    for (k in last..repl.size) {
        sb.append(repl[k])
    }
    return sb.toString()
}

func addGenerateParamValues(values: MapParams, parts: Array<String>, info: Info): Unit {
    let count = if (parts.size < info.params.size) { parts.size } else { info.params.size }
    for (i in 0..count) {
        if (parts[i].startsWith("[")) {
            let inner = fakeTrimSquareBrackets(parts[i])
            for (item in fakeLookupSplit(inner)) {
                values.add(info.params[i].field, item)
            }
        } else {
            values.add(info.params[i].field, parts[i])
        }
    }
}

func generateMapParams(info: Info, params: String): ?MapParams {
    if (info.params.size == 0 || params == "") {
        return None
    }
    let values = newMapParams()
    if (info.params.size == 1 && info.params[0].paramType == "string") {
        values.add(info.params[0].field, params)
    } else {
        addGenerateParamValues(values, fakeLookupSplit(params), info)
    }
    if (values.size() == 0) {
        return None
    }
    return Some(values)
}

func resolveLookupToken(f: Faker, name: String, params: String): Option<String> {
    let info = match (getFuncLookup(name)) {
        case Some(value) => value
        case None => return None
    }
    let mapParams = generateMapParams(info, params)
    match (info.generate) {
        case Some(generator) =>
            let value = generator(f, mapParams, info)
            return Some(anyToPlainString(value))
        case None => return None
    }
}
