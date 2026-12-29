package gofakeit4cj

import std.collection.ArrayList

// Generate callbacks for complex builtin lookup entries. Each keeps the
// upstream parameter parsing, validation and error messages.

func lookupLatitudeRange(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getFloat64(m, "min")
    let max = info.getFloat64(m, "max")
    return f.latitudeInRange(min, max)
}

func lookupLongitudeRange(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getFloat64(m, "min")
    let max = info.getFloat64(m, "max")
    return f.longitudeInRange(min, max)
}

func passwordDraw(f: Faker, groups: ArrayList<(String, Int64)>, total: Int64): Rune {
    let r = f.nextIndex(total)
    var picked = groups[0][0]
    var acc = 0
    for (group in groups) {
        acc += group[1]
        if (acc > r) {
            picked = group[0]
            break
        }
    }
    let chars = picked.toRuneArray()
    return chars[f.nextIndex(chars.size)]
}

class PasswordSets {
    let active: ArrayList<(String, Int64)>
    let nonSpace: ArrayList<(String, Int64)>
    let totalWeight: Int64
    let nonSpaceWeight: Int64

    init(active!: ArrayList<(String, Int64)>, nonSpace!: ArrayList<(String, Int64)>, totalWeight!: Int64, nonSpaceWeight!: Int64) {
        this.active = active
        this.nonSpace = nonSpace
        this.totalWeight = totalWeight
        this.nonSpaceWeight = nonSpaceWeight
    }
}

func passwordDefaultGroups(): ArrayList<(String, Int64)> {
    let groups = ArrayList<(String, Int64)>()
    groups.add(("abcdefghijklmnopqrstuvwxyz", 4))
    groups.add(("ABCDEFGHIJKLMNOPQRSTUVWXYZ", 4))
    groups.add(("0123456789", 3))
    return groups
}

func passwordBuildSets(flags: Int64): PasswordSets {
    let active = ArrayList<(String, Int64)>()
    let nonSpace = ArrayList<(String, Int64)>()
    var totalWeight = 0
    var nonSpaceWeight = 0
    let definitions: Array<(Int64, String, Int64, Bool)> = [
        (1, "abcdefghijklmnopqrstuvwxyz", 4, false),
        (2, "ABCDEFGHIJKLMNOPQRSTUVWXYZ", 4, false),
        (4, "0123456789", 3, false),
        (8, "!@.-_*", 2, false),
        (16, " ", 1, true)
    ]
    for (definition in definitions) {
        if ((flags & definition[0]) != 0) {
            active.add((definition[1], definition[2]))
            totalWeight += definition[2]
            if (!definition[3]) {
                nonSpace.add((definition[1], definition[2]))
                nonSpaceWeight += definition[2]
            }
        }
    }
    if (active.size == 0) {
        for (group in passwordDefaultGroups()) {
            active.add(group)
            nonSpace.add(group)
        }
        totalWeight = 11
        nonSpaceWeight = 11
    } else if (nonSpaceWeight == 0) {
        for (group in passwordDefaultGroups()) {
            nonSpace.add(group)
        }
        nonSpaceWeight = 11
    }
    return PasswordSets(active: active, nonSpace: nonSpace, totalWeight: totalWeight, nonSpaceWeight: nonSpaceWeight)
}

func passwordFillChars(f: Faker, sets: PasswordSets, length: Int64, hasSpace: Bool): Array<Rune> {
    let chars = Array<Rune>(length, repeat: r' ')
    let guaranteed = sets.nonSpace.size
    for (i in 0..guaranteed) {
        let group = sets.nonSpace[i]
        let set = group[0].toRuneArray()
        chars[i] = set[f.nextIndex(set.size)]
    }
    var end = guaranteed
    if (hasSpace) {
        chars[end] = r' '
        end++
    }
    for (i in end..length) {
        chars[i] = passwordDraw(f, sets.active, sets.totalWeight)
    }
    for (i in 0..length) {
        let j = f.nextIndex(i + 1)
        let tmp = chars[i]
        chars[i] = chars[j]
        chars[j] = tmp
    }
    return chars
}

func passwordFixEdges(f: Faker, chars: Array<Rune>, sets: PasswordSets): Unit {
    let length = chars.size
    if (chars[0] == r' ') {
        for (i in 1..length - 1) {
            if (chars[i] != r' ') {
                let tmp = chars[0]
                chars[0] = chars[i]
                chars[i] = tmp
                break
            }
        }
        if (chars[0] == r' ') { chars[0] = passwordDraw(f, sets.nonSpace, sets.nonSpaceWeight) }
    }
    if (chars[length - 1] == r' ') {
        var i = length - 2
        while (i >= 1) {
            if (chars[i] != r' ') {
                let tmp = chars[length - 1]
                chars[length - 1] = chars[i]
                chars[i] = tmp
                break
            }
            i--
        }
        if (chars[length - 1] == r' ') { chars[length - 1] = passwordDraw(f, sets.nonSpace, sets.nonSpaceWeight) }
    }
}

func passwordLookupGenerate(f: Faker, flags: Int64, num: Int64): String {
    var length = num
    if (length < 5) {
        length = 5
    }
    let sets = passwordBuildSets(flags)
    let chars = passwordFillChars(f, sets, length, (flags & 16) != 0)
    passwordFixEdges(f, chars, sets)
    let sb = StringBuilder()
    for (c in chars) {
        sb.append(c)
    }
    return sb.toString()
}

func lookupPassword(f: Faker, m: ?MapParams, info: Info): Any {
    var flags = 0
    if (info.getBool(m, "lower")) {
        flags = flags | 1
    }
    if (info.getBool(m, "upper")) {
        flags = flags | 2
    }
    if (info.getBool(m, "numeric")) {
        flags = flags | 4
    }
    if (info.getBool(m, "special")) {
        flags = flags | 8
    }
    if (info.getBool(m, "space")) {
        flags = flags | 16
    }
    let length = info.getInt(m, "length")
    return passwordLookupGenerate(f, flags, length)
}

func lookupFormatFields(m: ?MapParams, info: Info, field: String): Array<Field> {
    let raw = info.getStringArray(m, field)
    return formatFieldJsonValues(raw)
}

func lookupCSV(f: Faker, m: ?MapParams, info: Info): Any {
    let opts = CSVOptions(
        delimiter: info.getString(m, "delimiter"),
        rowCount: info.getInt(m, "rowcount"),
        fields: lookupFormatFields(m, info, "fields")
    )
    return f.csv(options: opts)
}

func lookupJSON(f: Faker, m: ?MapParams, info: Info): Any {
    let opts = JSONOptions(
        jsonType: info.getString(m, "type"),
        rowCount: info.getInt(m, "rowcount"),
        indent: info.getBool(m, "indent"),
        fields: lookupFormatFields(m, info, "fields")
    )
    return f.json(options: opts)
}

func lookupXML(f: Faker, m: ?MapParams, info: Info): Any {
    let opts = XMLOptions(
        xmlType: info.getString(m, "type"),
        rootElement: info.getString(m, "rootelement"),
        recordElement: info.getString(m, "recordelement"),
        rowCount: info.getInt(m, "rowcount"),
        indent: info.getBool(m, "indent"),
        fields: lookupFormatFields(m, info, "fields")
    )
    return f.xml(options: opts)
}

func lookupSQL(f: Faker, m: ?MapParams, info: Info): Any {
    let opts = SQLOptions(
        table: info.getString(m, "table"),
        count: info.getInt(m, "count"),
        fields: lookupFormatFields(m, info, "fields")
    )
    return f.sql(opts)
}

/// @throws IllegalArgumentException when a field JSON or lookup is invalid
func lookupFixedWidth(f: Faker, m: ?MapParams, info: Info): Any {
    let raw = info.getStringArray(m, "fields")
    let opts = FixedWidthOptions(rowCount: info.getInt(m, "rowcount"), fields: formatFieldJsonValues(raw))
    return f.fixedWidth(options: opts)
}

func lookupDice(f: Faker, m: ?MapParams, info: Info): Any {
    let numDice = info.getUint(m, "numdice")
    let sides = info.getUintArray(m, "sides")
    return f.dice(numDice, sides)
}

/// @throws IllegalArgumentException when str is longer than 1000 characters
func lookupGenerate(f: Faker, m: ?MapParams, info: Info): Any {
    let text = info.getString(m, "str")
    if (text.size > 1000) {
        throw IllegalArgumentException("string length is too large. limit to 1000 characters")
    }
    return f.generate(text)
}

func svgTypeList(): String {
    let joined = StringBuilder()
    for (i in 0..D_HTML_SVG.size) {
        if (i > 0) {
            joined.append(",")
        }
        joined.append(D_HTML_SVG[i])
    }
    return joined.toString()
}

/// @throws IllegalArgumentException when width, height or type are invalid
func lookupSVG(f: Faker, m: ?MapParams, info: Info): Any {
    let width = info.getInt(m, "width")
    if (width < 10 || width >= 1000) {
        throw IllegalArgumentException("invalid image width, must be greater than 10, less than 1000")
    }
    let height = info.getInt(m, "height")
    if (height < 10 || height >= 1000) {
        throw IllegalArgumentException("invalid image height, must be greater than 10, less than 1000")
    }
    var kind = ""
    var colors = Array<String>()
    match (m) {
        case Some(map) =>
            let typeValues = map.get("type")
            if (typeValues.size > 0) {
                kind = typeValues[0]
            }
            let colorValues = map.get("colors")
            if (colorValues.size > 0) {
                colors = colorValues
            }
        case None => ()
    }
    if (kind == "") {
        kind = f.randomString(D_HTML_SVG)
    }
    var valid = false
    for (candidate in D_HTML_SVG) {
        if (kind == candidate) {
            valid = true
            break
        }
    }
    if (!valid) {
        throw IllegalArgumentException("invalid svg type, must be one of " + svgTypeList())
    }
    let opts = SVGOptions(width: width, height: height, svgType: kind, colors: colors)
    return f.svg(options: opts)
}

/// @throws IllegalArgumentException when str is longer than 500 characters
func lookupRegex(f: Faker, m: ?MapParams, info: Info): Any {
    let pattern = info.getString(m, "str")
    if (pattern.size > 500) {
        throw IllegalArgumentException("string length is too large. limit to 500 characters")
    }
    return f.regex(pattern)
}

/// @throws IllegalArgumentException when the template is missing or invalid
func lookupTemplate(f: Faker, m: ?MapParams, info: Info): Any {
    let templateText = info.getString(m, "template")
    var data: Any = ()
    try {
        data = info.getAny(m, "data")
    } catch (e: IllegalArgumentException) {
        data = ()
    }
    return f.template(templateText, options: TemplateOptions(data: data))
}

func lookupURLSlug(f: Faker, m: ?MapParams, info: Info): Any {
    var words = info.getInt(m, "words")
    if (words <= 0) {
        words = 3
    }
    return f.urlSlug(words: words)
}

func lookupNumber(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getInt(m, "min")
    let max = info.getInt(m, "max")
    return f.number(min, max)
}

func lookupUintN(f: Faker, m: ?MapParams, info: Info): Any {
    let n = info.getUint(m, "n")
    return f.uintN(UInt64(n))
}

func lookupUintRange(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getUint(m, "min")
    let max = info.getUint(m, "max")
    return f.uintRange(UInt64(min), UInt64(max))
}

func lookupIntN(f: Faker, m: ?MapParams, info: Info): Any {
    let n = info.getInt(m, "n")
    return f.intN(n)
}

func lookupIntRange(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getInt(m, "min")
    let max = info.getInt(m, "max")
    return f.intRange(min, max)
}

func lookupFloat32Range(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getFloat32(m, "min")
    let max = info.getFloat32(m, "max")
    return f.float32Range(min, max)
}

func lookupFloat64Range(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getFloat64(m, "min")
    let max = info.getFloat64(m, "max")
    return f.float64Range(min, max)
}

func lookupShuffleInts(f: Faker, m: ?MapParams, info: Info): Any {
    let values = info.getIntArray(m, "ints")
    f.shuffleInts(values)
    return values
}

func lookupRandomInt(f: Faker, m: ?MapParams, info: Info): Any {
    let values = info.getIntArray(m, "ints")
    return f.randomInt(values)
}

func lookupRandomUint(f: Faker, m: ?MapParams, info: Info): Any {
    let values = info.getUintArray(m, "uints")
    let converted = Array<UInt64>(values.size, repeat: 0u64)
    for (i in 0..values.size) {
        converted[i] = UInt64(values[i])
    }
    return f.randomUint(converted)
}

func lookupHexUint(f: Faker, m: ?MapParams, info: Info): Any {
    let bitSize = info.getInt(m, "bitSize")
    return f.hexUint(bitSize)
}

func lookupPrice(f: Faker, m: ?MapParams, info: Info): Any {
    let min = info.getFloat64(m, "min")
    let max = info.getFloat64(m, "max")
    return f.price(min, max)
}

func lookupTeams(f: Faker, m: ?MapParams, info: Info): Any {
    let people = info.getStringArray(m, "people")
    let teamNames = info.getStringArray(m, "teams")
    return f.teams(people, teamNames)
}

func lookupLetterN(f: Faker, m: ?MapParams, info: Info): Any {
    let count = info.getUint(m, "count")
    return f.letterN(count)
}

func lookupDigitN(f: Faker, m: ?MapParams, info: Info): Any {
    let count = info.getUint(m, "count")
    return f.digitN(count)
}

func lookupNumerify(f: Faker, m: ?MapParams, info: Info): Any {
    let pattern = info.getString(m, "str")
    return f.numerify(pattern)
}

func lookupLexify(f: Faker, m: ?MapParams, info: Info): Any {
    let pattern = info.getString(m, "str")
    return f.lexify(pattern)
}

func lookupShuffleStrings(f: Faker, m: ?MapParams, info: Info): Any {
    let values = info.getStringArray(m, "strs")
    f.shuffleStrings(values)
    return values
}

func lookupRandomString(f: Faker, m: ?MapParams, info: Info): Any {
    let values = info.getStringArray(m, "strs")
    return f.randomString(values)
}

/// @throws IllegalArgumentException when wordcount is outside 1..50
func lookupLoremIpsumSentence(f: Faker, m: ?MapParams, info: Info): Any {
    let wordCount = info.getInt(m, "wordcount")
    if (wordCount <= 0 || wordCount > 50) {
        throw IllegalArgumentException("invalid word count, must be greater than 0, less than 50")
    }
    return f.loremIpsumSentence(wordCount)
}

/// @throws IllegalArgumentException when a count is outside its allowed range
func lookupLoremIpsumParagraph(f: Faker, m: ?MapParams, info: Info): Any {
    let paragraphCount = info.getInt(m, "paragraphcount")
    if (paragraphCount <= 0 || paragraphCount > 20) {
        throw IllegalArgumentException("invalid paragraph count, must be greater than 0, less than 20")
    }
    let sentenceCount = info.getInt(m, "sentencecount")
    if (sentenceCount <= 0 || sentenceCount > 20) {
        throw IllegalArgumentException("invalid sentence count, must be greater than 0, less than 20")
    }
    let wordCount = info.getInt(m, "wordcount")
    if (wordCount <= 0 || wordCount > 50) {
        throw IllegalArgumentException("invalid word count, must be greater than 0, less than 50")
    }
    let separator = info.getString(m, "paragraphseparator")
    return f.loremIpsumParagraph(paragraphCount, sentenceCount, wordCount, separator)
}

func lookupWeighted(f: Faker, m: ?MapParams, info: Info): Any {
    let options = info.getStringArray(m, "options")
    let rawWeights = info.getFloat32Array(m, "weights")
    let weights = Array<Float64>(rawWeights.size, repeat: 0.0)
    for (i in 0..rawWeights.size) {
        weights[i] = Float64(rawWeights[i])
    }
    return f.weighted<String>(options, weights)
}

/// @throws IllegalArgumentException when width is outside 10..999
func lookupImageJpeg(f: Faker, m: ?MapParams, info: Info): Any {
    let width = info.getInt(m, "width")
    if (width < 10 || width >= 1000) {
        throw IllegalArgumentException("invalid image width, must be greater than 10, less than 1000")
    }
    let height = info.getInt(m, "height")
    if (height < 10 || height >= 1000) {
        throw IllegalArgumentException("invalid image height, must be greater than 10, less than 1000")
    }
    return f.imageJpeg(width, height)
}

/// @throws IllegalArgumentException when width is outside 10..999
func lookupImagePng(f: Faker, m: ?MapParams, info: Info): Any {
    let width = info.getInt(m, "width")
    if (width < 10 || width >= 1000) {
        throw IllegalArgumentException("invalid image width, must be greater than 10, less than 1000")
    }
    let height = info.getInt(m, "height")
    if (height < 10 || height >= 1000) {
        throw IllegalArgumentException("invalid image height, must be greater than 10, less than 1000")
    }
    return f.imagePng(width, height)
}

func lookupDate(f: Faker, m: ?MapParams, info: Info): Any {
    let format = info.getString(m, "format")
    let layout = dateLookupGoLayout(format)
    let dt = LayoutDateTime(year: f.year(), month: f.month(), day: f.day(), hour: f.hour(), minute: f.minute(), second: f.second(), nano: f.nanosecond())
    return layoutFormatDateTime(dt, layout)
}

/// @throws IllegalArgumentException when startdate or enddate does not match format
func lookupDateRange(f: Faker, m: ?MapParams, info: Info): Any {
    let format = info.getString(m, "format")
    let layout = javaDateTimeFormatToGolangFormat(format)
    let startText = info.getString(m, "startdate")
    let start = match (layoutParseLayout(layout, startText)) {
        case Some(value) => value
        case None => throw IllegalArgumentException("parsing time \"${startText}\" as \"${layout}\": cannot parse date")
    }
    let endText = info.getString(m, "enddate")
    let end = match (layoutParseLayout(layout, endText)) {
        case Some(value) => value
        case None => throw IllegalArgumentException("parsing time \"${endText}\" as \"${layout}\": cannot parse date")
    }
    let picked = layoutRandomDateTimeBetween(f, start, end)
    return layoutFormatDateTime(picked, layout)
}

func lookupTime(f: Faker, m: ?MapParams, info: Info): Any {
    let format = info.getString(m, "format")
    let layout = javaDateTimeFormatToGolangFormat(format)
    let dt = LayoutDateTime(year: 2000, month: 1, day: 1, hour: f.hour(), minute: f.minute(), second: f.second(), nano: f.nanosecond())
    return layoutFormatDateTime(dt, layout)
}

func lookupTimeRange(f: Faker, m: ?MapParams, info: Info): Any {
    let format = info.getString(m, "format")
    let layout = javaDateTimeFormatToGolangFormat(format)
    let startText = info.getString(m, "starttime")
    let startRaw = match (layoutParseLayout(layout, startText)) {
        case Some(value) => value
        case None => LayoutDateTime(year: 2000, month: 1, day: 1, hour: 0, minute: 0, second: 0, nano: 0)
    }
    let endText = info.getString(m, "endtime")
    let endRaw = match (layoutParseLayout(layout, endText)) {
        case Some(value) => value
        case None => LayoutDateTime(year: 2000, month: 1, day: 1, hour: 23, minute: 59, second: 59, nano: 999999999)
    }
    let start = layoutClockOnSafeDay(startRaw)
    let end = layoutClockOnSafeDay(endRaw)
    let picked = layoutDateTimeFromUnixNano(layoutRandomInt64(f, layoutDateTimeUnixNano(start), layoutDateTimeUnixNano(end)))
    return layoutFormatDateTime(picked, layout)
}

func lookupCreditCardNumber(f: Faker, m: ?MapParams, info: Info): Any {
    let types = info.getStringArray(m, "types")
    var selectedTypes = types
    if (types.size == 1 && types[0] == "all") {
        selectedTypes = Array<String>()
    }
    var bins = Array<String>()
    try {
        bins = info.getStringArray(m, "bins")
    } catch (e: IllegalArgumentException) {
        bins = Array<String>()
    }
    let gaps = info.getBool(m, "gaps")
    return f.creditCardNumber(CreditCardOptions(types: selectedTypes, bins: bins, gaps: gaps))
}
