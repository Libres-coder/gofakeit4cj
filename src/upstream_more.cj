package gofakeit4cj

import std.convert.Parsable
import std.collection.ArrayList

// Hand-written ports of gofakeit logic functions (batch 2). Upstream:
// brianvoe/gofakeit (MIT License; see NOTICE). Method names follow upstream
// lowerCamelCase identifiers so the parity matrix can map them 1:1.

/// Formats a non-negative Float64 with exactly one decimal digit.
func formatOneDecimal(value: Float64): String {
    let tenths = Int64(value * 10.0 + 0.5)
    return "${tenths / 10}.${tenths % 10}"
}

/// Upstream `getArticle`: picks "a" or "an" by the sound of [text].
func articleFor(text: String): String {
    if (text == "") {
        return ""
    }
    let word = asciiLower(text)
    let silentH: Array<String> = ["heir", "honest", "honor", "honour", "hour"]
    for (prefix in silentH) {
        if (word.startsWith(prefix)) {
            return "an"
        }
    }
    let consonantSound: Array<String> = ["eu", "once", "one", "unicorn", "uniform", "union", "unique", "unit", "univers", "us", "uten", "util"]
    for (prefix in consonantSound) {
        if (word.startsWith(prefix)) {
            return "a"
        }
    }
    for (c in word.runes()) {
        if (c == r'a' || c == r'e' || c == r'i' || c == r'o' || c == r'u') {
            return "an"
        }
        break
    }
    return "a"
}

/// Keeps only ASCII lower-case letters and digits of [text] (for URL slugs).
func slugPart(text: String): String {
    let sb = StringBuilder(text.size)
    for (c in text.runes()) {
        if ((c >= r'a' && c <= r'z') || (c >= r'0' && c <= r'9')) {
            sb.append(c)
        } else if (c >= r'A' && c <= r'Z') {
            sb.append(Rune(UInt32(c) + 32u32))
        }
    }
    return sb.toString()
}

extend Faker {
    // ------------------------------------------------------------------
    // address.go
    // ------------------------------------------------------------------

    /// Upstream `Unit`: random unit designation, e.g. "Apt 304".
    public func unit(): String {
        return "${D_ADDRESS_UNIT[nextIndex(D_ADDRESS_UNIT.size)]} ${numerify("###")}"
    }

    /// Upstream `LatitudeInRange`: random latitude in [min, max].
    ///
    /// @throws IllegalArgumentException when min > max or a bound is outside [-90, 90]
    public func latitudeInRange(min: Float64, max: Float64): Float64 {
        if (min > max || min < -90.0 || min > 90.0 || max < -90.0 || max > 90.0) {
            throw IllegalArgumentException("invalid min or max range, must be valid floats and between -90 and 90")
        }
        return float64Range(min, max)
    }

    /// Upstream `LongitudeInRange`: random longitude in [min, max].
    ///
    /// @throws IllegalArgumentException when min > max or a bound is outside [-180, 180]
    public func longitudeInRange(min: Float64, max: Float64): Float64 {
        if (min > max || min < -180.0 || min > 180.0 || max < -180.0 || max > 180.0) {
            throw IllegalArgumentException("invalid min or max range, must be valid floats and between -180 and 180")
        }
        return float64Range(min, max)
    }

    // ------------------------------------------------------------------
    // airline.go
    // ------------------------------------------------------------------

    /// Upstream `AirlineFlightNumber`: two upper-case letters followed by 1-4 digits.
    public func airlineFlightNumber(): String {
        let code = "${letterCase(true)}${letterCase(true)}"
        return "${code}${number(1, 9999)}"
    }

    /// Upstream `AirlineRecordLocator`: six upper-case letters.
    public func airlineRecordLocator(): String {
        let sb = StringBuilder(6)
        for (_ in 0..6) {
            sb.append(letterCase(true))
        }
        return sb.toString()
    }

    /// Upstream `AirlineSeat`: seat such as "12A" (rows 1-60, seats A-K without I).
    public func airlineSeat(): String {
        let seats: Array<String> = ["A", "B", "C", "D", "E", "F", "G", "H", "J", "K"]
        return "${number(1, 60)}${seats[nextIndex(seats.size)]}"
    }

    // ------------------------------------------------------------------
    // beer.go
    // ------------------------------------------------------------------

    /// Upstream `BeerAlcohol`: random alcohol percentage, e.g. "5.4%".
    public func beerAlcohol(): String {
        return "${formatOneDecimal(float64Range(2.0, 10.0))}%"
    }

    /// Upstream `BeerIbu`: random bitterness value, e.g. "42 IBU".
    public func beerIbu(): String {
        return "${number(10, 100)} IBU"
    }

    /// Upstream `BeerBlg`: random wort gravity, e.g. "12.5°Blg".
    public func beerBlg(): String {
        return "${formatOneDecimal(float64Range(5.0, 20.0))}°Blg"
    }

    // ------------------------------------------------------------------
    // color.go
    // ------------------------------------------------------------------

    /// Upstream `NiceColors`: a curated palette of five hex colours.
    public func niceColors(): Array<String> {
        return D_COLORS_NICE[nextIndex(D_COLORS_NICE.size)].clone()
    }

    /// Upstream `HSLColor`: [hue 0-360, saturation 0-100, lightness 0-100].
    public func hslColor(): Array<Int64> {
        return [number(0, 360), number(0, 100), number(0, 100)]
    }

    // ------------------------------------------------------------------
    // datetime.go
    // ------------------------------------------------------------------

    /// Upstream `TimeZoneOffset`: random time zone UTC offset in hours (e.g. -5.5).
    public func timeZoneOffset(): Float64 {
        return Float64.parse(D_TIMEZONE_OFFSET[nextIndex(D_TIMEZONE_OFFSET.size)])
    }

    // ------------------------------------------------------------------
    // food.go (template-free meals)
    // ------------------------------------------------------------------

    /// Upstream `Breakfast`: random breakfast dish, first letter upper-cased.
    public func breakfast(): String {
        return capitalize(D_FOOD_BREAKFAST[nextIndex(D_FOOD_BREAKFAST.size)])
    }

    /// Upstream `Lunch`: random lunch dish, first letter upper-cased.
    public func lunch(): String {
        return capitalize(D_FOOD_LUNCH[nextIndex(D_FOOD_LUNCH.size)])
    }

    /// Upstream `Dinner`: random dinner dish, first letter upper-cased.
    public func dinner(): String {
        return capitalize(D_FOOD_DINNER[nextIndex(D_FOOD_DINNER.size)])
    }

    /// Upstream `Drink`: random drink, first letter upper-cased.
    public func drink(): String {
        return capitalize(D_FOOD_DRINK[nextIndex(D_FOOD_DRINK.size)])
    }

    /// Upstream `Snack`: random snack, first letter upper-cased.
    public func snack(): String {
        return capitalize(D_FOOD_SNACK[nextIndex(D_FOOD_SNACK.size)])
    }

    /// Upstream `Dessert`: random dessert, first letter upper-cased.
    public func dessert(): String {
        return capitalize(D_FOOD_DESSERT[nextIndex(D_FOOD_DESSERT.size)])
    }

    // ------------------------------------------------------------------
    // internet.go
    // ------------------------------------------------------------------

    /// Upstream `UrlSlug`: hyphen-joined slug of [words] lorem words (default 3).
    public func urlSlug(words!: Int64 = 3): String {
        var count = words
        if (count <= 0) {
            count = 3
        }
        let sb = StringBuilder()
        for (i in 0..count) {
            if (i > 0) {
                sb.append("-")
            }
            sb.append(slugPart(asciiLower(word())))
        }
        return sb.toString()
    }

    /// Upstream `HTTPStatusCodeSimple`: common HTTP status code as integer.
    public func httpStatusCodeSimple(): Int64 {
        return Int64.parse(D_INTERNET_HTTP_STATUS_SIMPLE[nextIndex(D_INTERNET_HTTP_STATUS_SIMPLE.size)])
    }

    /// Upstream `LogLevel`: log level for "general", "syslog" or "apache" (unknown falls back to general).
    public func logLevel(logType: String): String {
        if (logType == "syslog") {
            return D_LOGLEVELS_SYSLOG[nextIndex(D_LOGLEVELS_SYSLOG.size)]
        }
        if (logType == "apache") {
            return D_LOGLEVELS_APACHE[nextIndex(D_LOGLEVELS_APACHE.size)]
        }
        return D_LOGLEVELS_GENERAL[nextIndex(D_LOGLEVELS_GENERAL.size)]
    }

    func linuxPlatformToken(): String {
        return "X11; Linux ${D_COMPUTER_LINUX_PROCESSOR[nextIndex(D_COMPUTER_LINUX_PROCESSOR.size)]}"
    }

    func macPlatformToken(): String {
        return "Macintosh; ${D_COMPUTER_MAC_PROCESSOR[nextIndex(D_COMPUTER_MAC_PROCESSOR.size)]} Mac OS X 10_${number(5, 9)}_${number(0, 10)}"
    }

    func windowsPlatformToken(): String {
        return D_COMPUTER_WINDOWS_PLATFORM[nextIndex(D_COMPUTER_WINDOWS_PLATFORM.size)]
    }

    func randomPlatformToken(): String {
        let choice = number(0, 2)
        if (choice == 0) {
            return linuxPlatformToken()
        }
        if (choice == 1) {
            return macPlatformToken()
        }
        return windowsPlatformToken()
    }

    /// Upstream `ChromeUserAgent`: random Chrome browser user agent.
    public func chromeUserAgent(): String {
        let randNum1 = "${number(531, 536)}${number(0, 2)}"
        let randNum2 = number(36, 40)
        let randNum3 = number(800, 899)
        return "Mozilla/5.0 (${randomPlatformToken()}) AppleWebKit/${randNum1} (KHTML, like Gecko) Chrome/${randNum2}.0.${randNum3}.0 Mobile Safari/${randNum1}"
    }

    /// Upstream `FirefoxUserAgent`: random Firefox browser user agent.
    public func firefoxUserAgent(): String {
        let ver = "Gecko/${date().replace("-", "")} Firefox/${number(35, 37)}.0"
        let platforms: Array<String> = [
            "(${windowsPlatformToken()}; en-US; rv:1.9.${number(0, 3)}.20) ${ver}",
            "(${linuxPlatformToken()}; rv:${number(5, 8)}.0) ${ver}",
            "(${macPlatformToken()} rv:${number(2, 7)}.0) ${ver}"
        ]
        return "Mozilla/5.0 ${platforms[nextIndex(platforms.size)]}"
    }

    /// Upstream `SafariUserAgent`: random Safari browser user agent.
    public func safariUserAgent(): String {
        let randNum = "${number(531, 536)}.${number(1, 51)}.${number(1, 8)}"
        let ver = "${number(4, 6)}.${number(0, 2)}"
        let mobileDevices: Array<String> = ["iPhone; CPU iPhone OS", "iPad; CPU OS"]
        let platforms: Array<String> = [
            "(Windows; U; ${windowsPlatformToken()}) AppleWebKit/${randNum} (KHTML, like Gecko) Version/${ver} Safari/${randNum}",
            "(${macPlatformToken()} rv:${number(4, 7)}.0; en-US) AppleWebKit/${randNum} (KHTML, like Gecko) Version/${ver} Safari/${randNum}",
            "(${mobileDevices[nextIndex(mobileDevices.size)]} ${number(7, 9)}_${number(0, 3)}_${number(1, 3)} like Mac OS X; en-US) AppleWebKit/${randNum} (KHTML, like Gecko) Version/${number(3, 5)}.0.5 Mobile/8B${number(111, 120)} Safari/6${randNum}"
        ]
        return "Mozilla/5.0 ${platforms[nextIndex(platforms.size)]}"
    }

    /// Upstream `OperaUserAgent`: random Opera browser user agent.
    public func operaUserAgent(): String {
        let platform = "(${randomPlatformToken()}; en-US) Presto/2.${number(8, 13)}.${number(160, 355)} Version/${number(10, 13)}.00"
        return "Opera/${number(8, 10)}.${number(10, 99)} ${platform}"
    }

    // ------------------------------------------------------------------
    // misc.go
    // ------------------------------------------------------------------

    /// Upstream `FlipACoin`: "Heads" or "Tails".
    public func flipACoin(): String {
        if (bool()) {
            return "Heads"
        }
        return "Tails"
    }

    // ------------------------------------------------------------------
    // number.go
    // ------------------------------------------------------------------

    /// Upstream `Uint`: random UInt64 over the full range.
    public func uint(): UInt64 {
        return rng.nextUInt64()
    }

    /// Upstream `UintN`: random UInt64 in [0, n); returns 0 when n == 0.
    public func uintN(n: UInt64): UInt64 {
        if (n == 0u64) {
            return 0u64
        }
        return rng.nextUInt64(n)
    }

    /// Upstream `Uint8`: random UInt8 over the full range.
    public func uint8(): UInt8 {
        return UInt8(rng.nextUInt64(256u64))
    }

    /// Upstream `Uint16`: random UInt16 over the full range.
    public func uint16(): UInt16 {
        return UInt16(rng.nextUInt64(65536u64))
    }

    /// Upstream `Uint32`: random UInt32 over the full range.
    public func uint32(): UInt32 {
        return UInt32(rng.nextUInt64(4294967296u64))
    }

    /// Upstream `UintRange`: random UInt64 in [min, max] (both inclusive).
    ///
    /// @throws IllegalArgumentException when min > max
    public func uintRange(min: UInt64, max: UInt64): UInt64 {
        if (min > max) {
            throw IllegalArgumentException("min (${min}) must be <= max (${max})")
        }
        if (min == max) {
            return min
        }
        let distance = max - min
        if (distance < UInt64.Max) {
            return rng.nextUInt64(distance + 1u64) + min
        }
        // distance == UInt64.Max means the range is the full UInt64 space.
        return rng.nextUInt64()
    }

    /// Upstream `Int`: random Int64 over the full range.
    public func int(): Int64 {
        return rng.nextInt64()
    }

    /// Upstream `IntN`: random Int64 in [0, n); returns 0 when n <= 0.
    public func intN(n: Int64): Int64 {
        return int64Below(n)
    }

    /// Upstream `Int8`: random Int8 over the full range.
    public func int8(): Int8 {
        return Int8(number(-128, 127))
    }

    /// Upstream `Int16`: random Int16 over the full range.
    public func int16(): Int16 {
        return Int16(number(-32768, 32767))
    }

    /// Upstream `Int32`: random Int32 over the full range.
    public func int32(): Int32 {
        return Int32(number(-2147483648, 2147483647))
    }

    /// Upstream `IntRange`: random Int64 in [min, max] (both inclusive).
    public func intRange(min: Int64, max: Int64): Int64 {
        return number(min, max)
    }

    /// Upstream `Float32`: random Float32 in [0, 1).
    public func float32(): Float32 {
        return Float32(rng.nextFloat64())
    }

    /// Upstream `Float32Range`: random Float32 in [min, max).
    ///
    /// @throws IllegalArgumentException when min > max
    public func float32Range(min: Float32, max: Float32): Float32 {
        if (min > max) {
            throw IllegalArgumentException("min (${min}) must be <= max (${max})")
        }
        if (!(min < max)) {
            return min
        }
        return min + Float32(rng.nextFloat64()) * (max - min)
    }

    /// Upstream `ShuffleInts`: shuffles [a] in place.
    public func shuffleInts(a: Array<Int64>): Unit {
        var i = a.size - 1
        while (i > 0) {
            let j = rng.nextInt64(i + 1)
            let tmp = a[i]
            a[i] = a[j]
            a[j] = tmp
            i--
        }
    }

    /// Upstream `RandomInt`: picks one element of [i] (0 for empty arrays).
    public func randomInt(i: Array<Int64>): Int64 {
        if (i.size == 0) {
            return 0
        }
        return i[nextIndex(i.size)]
    }

    /// Upstream `RandomUint`: picks one element of [u] (0 for empty arrays).
    public func randomUint(u: Array<UInt64>): UInt64 {
        if (u.size == 0) {
            return 0u64
        }
        return u[nextIndex(u.size)]
    }

    /// Upstream `HexUint`: "0x" followed by random hex digits sized by [bitSize].
    public func hexUint(bitSize: Int64): String {
        let hexLen = (bitSize >> 2) + 2
        if (hexLen <= 2) {
            return "0x"
        }
        let sb = StringBuilder(hexLen)
        sb.append("0x")
        for (_ in 2..hexLen) {
            sb.append(hexDigit())
        }
        return sb.toString()
    }

    // ------------------------------------------------------------------
    // string.go
    // ------------------------------------------------------------------

    /// Upstream `Digit`: one random decimal digit ("0"-"9").
    public func digit(): String {
        return Rune(UInt32(48) + UInt32(rng.nextInt64(10))).toString()
    }

    /// Upstream `DigitN`: [n] random decimal digits (n == 0 behaves like upstream and yields 1 digit).
    public func digitN(n: Int64): String {
        var count = n
        if (count == 0) {
            count = 1
        }
        if (count < 0) {
            return ""
        }
        let sb = StringBuilder(count)
        for (_ in 0..count) {
            sb.append(Rune(UInt32(48) + UInt32(rng.nextInt64(10))))
        }
        return sb.toString()
    }

    /// Upstream `Vowel`: one random ASCII vowel.
    public func vowel(): String {
        let vowels: Array<String> = ["a", "e", "i", "o", "u"]
        return vowels[nextIndex(vowels.size)]
    }

    /// Upstream `ShuffleStrings`: shuffles [a] in place.
    public func shuffleStrings(a: Array<String>): Unit {
        var i = a.size - 1
        while (i > 0) {
            let j = rng.nextInt64(i + 1)
            let tmp = a[i]
            a[i] = a[j]
            a[j] = tmp
            i--
        }
    }

    // ------------------------------------------------------------------
    // id.go
    // ------------------------------------------------------------------

    /// Upstream `ID`: 20-character identifier over a 32-char unambiguous alphabet.
    public func id(): String {
        let alphabet = "23456789abcdefgghjkmnpqrstuvwxyz"
        let length = 20
        let sb = StringBuilder(length)
        var cache = 0u64
        var bits = 0
        var produced = 0
        while (produced < length) {
            if (bits < 5) {
                cache = rng.nextUInt64()
                bits = 64
            }
            let index = Int64(cache & 31u64)
            cache = cache >> 5
            bits -= 5
            sb.append(alphabet[index..index + 1])
            produced++
        }
        return sb.toString()
    }

    // ------------------------------------------------------------------
    // game.go
    // ------------------------------------------------------------------

    /// Upstream `Gamertag`: random gamer tag such as "BraveWolf42".
    public func gamertag(): String {
        var value = ""
        let kind = number(1, 4)
        if (kind == 1) {
            value = "${capitalize(nounConcrete())}${capitalize(verbAction())}er"
        } else if (kind == 2) {
            value = "${capitalize(adjectiveDescriptive())}${capitalize(animal())}"
        } else if (kind == 3) {
            value = "${capitalize(adjectiveDescriptive())}${capitalize(nounConcrete())}"
        } else {
            value = "${capitalize(fruit())}${capitalize(adjectiveDescriptive())}"
        }
        if (int64Below(3) == 1) {
            value = value + digitN(number(1, 3))
        }
        return value.replace(" ", "")
    }

    /// Upstream `Dice`: rolls [numDice] dice with the given [sides] (defaults to 6).
    public func dice(numDice: Int64, sides: Array<Int64>): Array<Int64> {
        if (numDice <= 0) {
            return Array<Int64>()
        }
        let result = Array<Int64>(numDice, repeat: 0)
        for (i in 0..numDice) {
            if (sides.size == 0) {
                result[i] = number(1, 6)
            } else if (i < sides.size) {
                result[i] = number(1, sides[i])
            } else {
                result[i] = number(1, sides[0])
            }
        }
        return result
    }

    // ------------------------------------------------------------------
    // word_*.go aggregates
    // ------------------------------------------------------------------

    /// Upstream `Adjective`: random adjective of any subtype.
    public func adjective(): String {
        let kind = number(0, 6)
        if (kind == 0) {
            return adjectiveDescriptive()
        }
        if (kind == 1) {
            return adjectiveQuantitative()
        }
        if (kind == 2) {
            return adjectiveProper()
        }
        if (kind == 3) {
            return adjectiveDemonstrative()
        }
        if (kind == 4) {
            return adjectivePossessive()
        }
        if (kind == 5) {
            return adjectiveInterrogative()
        }
        return adjectiveIndefinite()
    }

    /// Upstream `Adverb`: random adverb of any subtype.
    public func adverb(): String {
        let kind = number(0, 6)
        if (kind == 0) {
            return adverbManner()
        }
        if (kind == 1) {
            return adverbDegree()
        }
        if (kind == 2) {
            return adverbPlace()
        }
        if (kind == 3) {
            return adverbTimeDefinite()
        }
        if (kind == 4) {
            return adverbTimeIndefinite()
        }
        if (kind == 5) {
            return adverbFrequencyDefinite()
        }
        return adverbFrequencyIndefinite()
    }

    /// Upstream `Connective`: random connective of any subtype.
    public func connective(): String {
        let kind = number(0, 5)
        if (kind == 0) {
            return connectiveTime()
        }
        if (kind == 1) {
            return connectiveComparative()
        }
        if (kind == 2) {
            return connectiveComplaint()
        }
        if (kind == 3) {
            return connectiveListing()
        }
        if (kind == 4) {
            return connectiveCasual()
        }
        return connectiveExamplify()
    }

    /// Upstream `Noun`: random noun of one of the eight noun subtypes.
    public func noun(): String {
        let kind = number(0, 7)
        if (kind == 0) {
            return nounCommon()
        }
        if (kind == 1) {
            return nounConcrete()
        }
        if (kind == 2) {
            return nounAbstract()
        }
        if (kind == 3) {
            return nounCollectivePeople()
        }
        if (kind == 4) {
            return nounCollectiveAnimal()
        }
        if (kind == 5) {
            return nounCollectiveThing()
        }
        if (kind == 6) {
            return nounCountable()
        }
        return nounUncountable()
    }

    /// Upstream `NounProper`: actor name, city name or first name.
    public func nounProper(): String {
        let kind = number(1, 3)
        if (kind == 1) {
            return D_CELEBRITY_ACTOR[nextIndex(D_CELEBRITY_ACTOR.size)]
        }
        if (kind == 2) {
            return D_ADDRESS_CITY[nextIndex(D_ADDRESS_CITY.size)]
        }
        return D_PERSON_FIRST[nextIndex(D_PERSON_FIRST.size)]
    }

    /// Upstream `Preposition`: random preposition of any subtype.
    public func preposition(): String {
        let kind = number(0, 2)
        if (kind == 0) {
            return prepositionSimple()
        }
        if (kind == 1) {
            return prepositionDouble()
        }
        return prepositionCompound()
    }

    /// Upstream `Pronoun`: random pronoun of any subtype.
    public func pronoun(): String {
        let kind = number(0, 7)
        if (kind == 0) {
            return pronounPersonal()
        }
        if (kind == 1) {
            return pronounObject()
        }
        if (kind == 2) {
            return pronounPossessive()
        }
        if (kind == 3) {
            return pronounReflective()
        }
        if (kind == 4) {
            return pronounIndefinite()
        }
        if (kind == 5) {
            return pronounDemonstrative()
        }
        if (kind == 6) {
            return pronounInterrogative()
        }
        return pronounRelative()
    }

    /// Upstream `Verb`: random verb of action, linking or helping type.
    public func verb(): String {
        let kind = number(0, 2)
        if (kind == 0) {
            return verbAction()
        }
        if (kind == 1) {
            return verbLinking()
        }
        return verbHelping()
    }

    // ------------------------------------------------------------------
    // text.go (phrase builders + Lorem Ipsum, template-free)
    // ------------------------------------------------------------------

    /// Upstream `LoremIpsumSentence`: [wordCount] lorem words, capitalised and ended with a period.
    public func loremIpsumSentence(wordCount: Int64): String {
        if (wordCount <= 0) {
            return ""
        }
        let sb = StringBuilder()
        for (i in 0..wordCount) {
            let w = loremIpsumWord()
            if (i == 0) {
                sb.append(capitalize(w))
            } else {
                sb.append(" ")
                sb.append(w)
            }
        }
        sb.append(".")
        return sb.toString()
    }

    /// Upstream `LoremIpsumParagraph`: paragraphs of lorem sentences joined by [separator].
    public func loremIpsumParagraph(paragraphCount: Int64, sentenceCount: Int64, wordCount: Int64, separator: String): String {
        if (paragraphCount <= 0 || sentenceCount <= 0 || wordCount <= 0) {
            return ""
        }
        let sb = StringBuilder()
        for (p in 0..paragraphCount) {
            for (s in 0..sentenceCount) {
                sb.append(loremIpsumSentence(wordCount))
                if (s < sentenceCount - 1) {
                    sb.append(" ")
                }
            }
            if (p < paragraphCount - 1) {
                sb.append(separator)
            }
        }
        return sb.toString()
    }

    func pickByWeights(weights: Array<Float64>): Int64 {
        var total = 0.0
        for (w in weights) {
            total = total + w
        }
        let roll = rng.nextFloat64() * total
        var acc = 0.0
        for (i in 0..weights.size - 1) {
            acc = acc + weights[i]
            if (acc > roll) {
                return i
            }
        }
        return weights.size - 1
    }

    /// Upstream `PhraseNoun`: optional adjective + noun, optionally with an article.
    public func phraseNoun(): String {
        var value = ""
        if (bool()) {
            value = "${adjectiveDescriptive()} ${noun()}"
        } else {
            value = noun()
        }
        let prob = pickByWeights([2.0, 1.5, 1.0])
        if (prob == 0) {
            value = "${articleFor(value)} ${value}"
        } else if (prob == 1) {
            value = "the ${value}"
        }
        return value
    }

    /// Upstream `PhraseAdverb`: manner adverb, optionally preceded by a degree adverb.
    public func phraseAdverb(): String {
        if (bool()) {
            return "${adverbDegree()} ${adverbManner()}"
        }
        return adverbManner()
    }

    /// Upstream `PhrasePreposition`: simple preposition + noun phrase.
    public func phrasePreposition(): String {
        return "${prepositionSimple()} ${phraseNoun()}"
    }

    /// Upstream `PhraseVerb`: optional adverb, action verb, optional noun/adverb/preposition phrases.
    public func phraseVerb(): String {
        let parts = ArrayList<String>()
        if (bool()) {
            parts.add(phraseAdverb())
        }
        parts.add(verbAction())
        if (bool()) {
            parts.add(phraseNoun())
        }
        if (bool()) {
            parts.add(phraseAdverb())
            if (bool()) {
                parts.add(phrasePreposition())
            }
            if (bool()) {
                parts.add(phraseAdverb())
            }
        }
        let sb = StringBuilder()
        for (i in 0..parts.size) {
            if (i > 0) {
                sb.append(" ")
            }
            sb.append(parts[i])
        }
        return sb.toString()
    }
}
