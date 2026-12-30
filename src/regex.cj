package gofakeit4cj

import std.collection.ArrayList
import std.sort.sort

// RE2-style regular expression generator (upstream generate.go Regex).
// The parser covers the common RE2/Perl syntax used by gofakeit: literals,
// escapes, Perl/POSIX/Unicode classes, groups, flags, quantifiers, anchors
// and alternation. Invalid patterns return the upstream error message.

enum RegexOp {
    | RgEmpty
    | RgLiteral
    | RgCharClass
    | RgAnyCharNotNL
    | RgAnyChar
    | RgBeginLine
    | RgEndLine
    | RgBeginText
    | RgEndText
    | RgWordBoundary
    | RgNoWordBoundary
    | RgCapture
    | RgStar
    | RgPlus
    | RgQuest
    | RgRepeat
    | RgConcat
    | RgAlternate
}

class RegexNode {
    var op: RegexOp
    var runes: Array<Rune>
    var subs: Array<RegexNode>
    var minRepeat: Int64
    var maxRepeat: Int64

    init(op!: RegexOp, runes!: Array<Rune> = Array<Rune>(), subs!: Array<RegexNode> = Array<RegexNode>(), minRepeat!: Int64 = 0, maxRepeat!: Int64 = -1) {
        this.op = op
        this.runes = runes
        this.subs = subs
        this.minRepeat = minRepeat
        this.maxRepeat = maxRepeat
    }
}

let REGEX_ALL_CHARS: String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789" + "@#$%&?|!(){}<>=*+-_:;,." + " "

func regexIsRepeatOp(op: RegexOp): Bool {
    match (op) {
        case RgStar => return true
        case RgPlus => return true
        case RgQuest => return true
        case RgRepeat => return true
        case _ => return false
    }
}

func regexCode(c: Rune): Int64 {
    return Int64(UInt32(c))
}

func regexRune(code: Int64): Rune {
    return Rune(UInt32(code))
}

func regexIsDigit(c: Rune): Bool {
    return c >= r'0' && c <= r'9'
}

func regexIsOctal(c: Rune): Bool {
    return c >= r'0' && c <= r'7'
}

func regexIsAsciiLetter(c: Rune): Bool {
    return (c >= r'a' && c <= r'z') || (c >= r'A' && c <= r'Z')
}

func regexIsAsciiAlnum(c: Rune): Bool {
    if (regexIsAsciiLetter(c)) {
        return true
    }
    return regexIsDigit(c)
}

func regexIsNameChar(c: Rune): Bool {
    return regexIsAsciiAlnum(c) || c == r'_'
}

func regexRuneUtf8Len(code: Int64): Int64 {
    if (code < 0x80) {
        return 1
    }
    if (code < 0x800) {
        return 2
    }
    if (code < 0x10000) {
        return 3
    }
    return 4
}

func regexHexValue(c: Rune): Int64 {
    if (c >= r'0' && c <= r'9') {
        return regexCode(c) - 48
    }
    if (c >= r'a' && c <= r'f') {
        return regexCode(c) - 87
    }
    if (c >= r'A' && c <= r'F') {
        return regexCode(c) - 55
    }
    return -1
}

func regexRunesSliceToString(runes: Array<Rune>, from: Int64, to: Int64): String {
    let sb = StringBuilder()
    for (i in from..to) {
        sb.append(runes[i])
    }
    return sb.toString()
}

func regexOpNode(op: RegexOp): RegexNode {
    return RegexNode(op: op)
}

func regexChildNode(op: RegexOp, child: RegexNode): RegexNode {
    let subs: Array<RegexNode> = [child]
    return RegexNode(op: op, subs: subs)
}

func regexNodesNode(op: RegexOp, nodes: Array<RegexNode>): RegexNode {
    return RegexNode(op: op, subs: nodes)
}

func regexLiteralRune(c: Rune): RegexNode {
    let runes: Array<Rune> = [c]
    return RegexNode(op: RgLiteral, runes: runes)
}

func regexPairsToRunes(ranges: Array<(Int64, Int64)>): Array<Rune> {
    let out = Array<Rune>(ranges.size * 2, repeat: r' ')
    for (i in 0..ranges.size) {
        out[i * 2] = regexRune(ranges[i][0])
        out[i * 2 + 1] = regexRune(ranges[i][1])
    }
    return out
}

func regexClassRanges(ranges: Array<(Int64, Int64)>): RegexNode {
    return RegexNode(op: RgCharClass, runes: regexPairsToRunes(ranges))
}

func mergeRanges(input: Array<(Int64, Int64)>): Array<(Int64, Int64)> {
    if (input.size == 0) {
        return input
    }
    let sorted = ArrayList<(Int64, Int64)>()
    for (pair in input) {
        sorted.add(pair)
    }
    sort(sorted, lessThan: {left: (Int64, Int64), right: (Int64, Int64) => left[0] < right[0]})
    let merged = ArrayList<(Int64, Int64)>()
    var current = sorted[0]
    for (i in 1..sorted.size) {
        let next = sorted[i]
        if (next[0] <= current[1] + 1) {
            if (next[1] > current[1]) {
                current = (current[0], next[1])
            }
        } else {
            merged.add(current)
            current = next
        }
    }
    merged.add(current)
    return merged.toArray()
}

func foldAsciiRanges(input: Array<(Int64, Int64)>): Array<(Int64, Int64)> {
    let out = ArrayList<(Int64, Int64)>()
    for (pair in input) {
        out.add(pair)
        let lowerLo = if (pair[0] < 97) { 97 } else { pair[0] }
        let lowerHi = if (pair[1] > 122) { 122 } else { pair[1] }
        if (lowerLo <= lowerHi) {
            out.add((lowerLo - 32, lowerHi - 32))
        }
        let upperLo = if (pair[0] < 65) { 65 } else { pair[0] }
        let upperHi = if (pair[1] > 90) { 90 } else { pair[1] }
        if (upperLo <= upperHi) {
            out.add((upperLo + 32, upperHi + 32))
        }
    }
    return out.toArray()
}

func complementRanges(input: Array<(Int64, Int64)>): Array<(Int64, Int64)> {
    let out = ArrayList<(Int64, Int64)>()
    var cursor: Int64 = 0
    for (pair in input) {
        if (pair[0] > cursor) {
            out.add((cursor, pair[0] - 1))
        }
        cursor = pair[1] + 1
    }
    if (cursor <= 0x10FFFF) {
        out.add((cursor, 0x10FFFF))
    }
    return out.toArray()
}

func asciiLetterRanges(): Array<(Int64, Int64)> {
    let ranges: Array<(Int64, Int64)> = [(65, 90), (97, 122)]
    return ranges
}

func digitRanges(): Array<(Int64, Int64)> {
    let ranges: Array<(Int64, Int64)> = [(48, 57)]
    return ranges
}

func spaceRanges(): Array<(Int64, Int64)> {
    let ranges: Array<(Int64, Int64)> = [(9, 10), (12, 13), (32, 32)]
    return ranges
}

func wordRanges(): Array<(Int64, Int64)> {
    let ranges: Array<(Int64, Int64)> = [(48, 57), (65, 90), (95, 95), (97, 122)]
    return ranges
}

func punctuationRanges(): Array<(Int64, Int64)> {
    let ranges: Array<(Int64, Int64)> = [(33, 47), (58, 64), (91, 96), (123, 126)]
    return ranges
}

func perlClassRanges(name: Rune): Array<(Int64, Int64)> {
    if (name == r'd') {
        return digitRanges()
    }
    if (name == r'D') {
        return complementRanges(digitRanges())
    }
    if (name == r's') {
        return spaceRanges()
    }
    if (name == r'S') {
        return complementRanges(spaceRanges())
    }
    if (name == r'w') {
        return wordRanges()
    }
    return complementRanges(wordRanges())
}

func posixClassRanges(name: String): Array<(Int64, Int64)> {
    if (name == "alnum") {
        let ranges: Array<(Int64, Int64)> = [(48, 57), (65, 90), (97, 122)]
        return ranges
    }
    if (name == "alpha") {
        return asciiLetterRanges()
    }
    if (name == "ascii") {
        let ranges: Array<(Int64, Int64)> = [(0, 127)]
        return ranges
    }
    if (name == "blank") {
        let ranges: Array<(Int64, Int64)> = [(9, 9), (32, 32)]
        return ranges
    }
    if (name == "cntrl") {
        let ranges: Array<(Int64, Int64)> = [(0, 31), (127, 127)]
        return ranges
    }
    if (name == "digit") {
        return digitRanges()
    }
    if (name == "graph") {
        let ranges: Array<(Int64, Int64)> = [(33, 126)]
        return ranges
    }
    if (name == "lower") {
        let ranges: Array<(Int64, Int64)> = [(97, 122)]
        return ranges
    }
    if (name == "print") {
        let ranges: Array<(Int64, Int64)> = [(32, 126)]
        return ranges
    }
    if (name == "punct") {
        return punctuationRanges()
    }
    if (name == "space") {
        let ranges: Array<(Int64, Int64)> = [(9, 13), (32, 32)]
        return ranges
    }
    if (name == "upper") {
        let ranges: Array<(Int64, Int64)> = [(65, 90)]
        return ranges
    }
    if (name == "word") {
        return wordRanges()
    }
    if (name == "xdigit") {
        let ranges: Array<(Int64, Int64)> = [(48, 57), (65, 70), (97, 102)]
        return ranges
    }
    return Array<(Int64, Int64)>()
}

func normalizePropName(name: String): String {
    let sb = StringBuilder()
    for (c in name.runes()) {
        if (c == r'_' || c == r'-' || c == r' ') {
            continue
        }
        if (c >= r'A' && c <= r'Z') {
            sb.append(Rune(UInt32(c) + UInt32(32)))
        } else {
            sb.append(c)
        }
    }
    return sb.toString()
}

func sampleRange(lo: Int64, hi: Int64): Array<(Int64, Int64)> {
    let ranges: Array<(Int64, Int64)> = [(lo, hi)]
    return ranges
}

func unicodePropRanges(name: String): Array<(Int64, Int64)> {
    let key = normalizePropName(name)
    if (key == "l" || key == "letter" || key == "latin") {
        return asciiLetterRanges()
    }
    if (key == "lu" || key == "uppercaseletter") {
        return sampleRange(65, 90)
    }
    if (key == "ll" || key == "lowercaseletter") {
        return sampleRange(97, 122)
    }
    if (key == "lt" || key == "titlecaseletter") {
        return sampleRange(0x01C5, 0x01C5)
    }
    if (key == "lm" || key == "modifierletter") {
        return sampleRange(0x02B0, 0x02B0)
    }
    if (key == "lo" || key == "otherletter") {
        return sampleRange(0x4E00, 0x4E00)
    }
    if (key == "m" || key == "mark") {
        return sampleRange(0x0301, 0x0301)
    }
    if (key == "n" || key == "number" || key == "nd" || key == "decimalnumber") {
        return digitRanges()
    }
    if (key == "nl" || key == "letternumber") {
        return sampleRange(0x2160, 0x2160)
    }
    if (key == "no" || key == "othernumber") {
        return sampleRange(0x00B2, 0x00B2)
    }
    if (key == "p" || key == "punctuation") {
        return punctuationRanges()
    }
    if (key == "s" || key == "symbol") {
        let ranges: Array<(Int64, Int64)> = [(36, 36), (43, 43), (60, 62), (94, 94), (96, 96), (124, 124), (126, 126)]
        return ranges
    }
    if (key == "z" || key == "zs" || key == "separator" || key == "spaceseparator") {
        return sampleRange(32, 32)
    }
    if (key == "ascii") {
        return sampleRange(0, 127)
    }
    if (key == "greek") {
        return sampleRange(0x03B1, 0x03C9)
    }
    if (key == "cyrillic") {
        return sampleRange(0x0430, 0x044F)
    }
    if (key == "han") {
        return sampleRange(0x4E00, 0x4E20)
    }
    if (key == "hiragana") {
        return sampleRange(0x3041, 0x3096)
    }
    if (key == "katakana") {
        return sampleRange(0x30A1, 0x30FA)
    }
    if (key == "arabic") {
        return sampleRange(0x0627, 0x064A)
    }
    if (key == "hebrew") {
        return sampleRange(0x05D0, 0x05EA)
    }
    if (key == "hangul") {
        return sampleRange(0xAC00, 0xAD00)
    }
    if (key == "devanagari") {
        return sampleRange(0x0905, 0x0939)
    }
    if (key == "thai") {
        return sampleRange(0x0E01, 0x0E30)
    }
    return Array<(Int64, Int64)>()
}

class RegexParser {
    let src: Array<Rune>
    var pos: Int64 = 0
    var foldCase: Bool = false
    var multiLine: Bool = false
    var dotAll: Bool = false

    init(pattern: String) {
        this.src = pattern.toRuneArray()
    }

    /// @throws IllegalArgumentException when the pattern is malformed
    func parse(): RegexNode {
        let node = parseAlternate()
        if (pos < src.size) {
            throw IllegalArgumentException("unexpected character in regex")
        }
        return node
    }

    /// @throws IllegalArgumentException when the pattern is malformed
    func parseAlternate(): RegexNode {
        let branches = ArrayList<RegexNode>()
        branches.add(parseConcat())
        while (pos < src.size && src[pos] == r'|') {
            pos++
            branches.add(parseConcat())
        }
        if (branches.size == 1) {
            return branches[0]
        }
        return regexNodesNode(RgAlternate, branches.toArray())
    }

    /// @throws IllegalArgumentException when the pattern is malformed
    func parseConcat(): RegexNode {
        let nodes = ArrayList<RegexNode>()
        while (pos < src.size && src[pos] != r'|' && src[pos] != r')') {
            if (tryParseInlineFlags()) {
                continue
            }
            nodes.add(parseRepeat())
        }
        if (nodes.size == 0) {
            return regexOpNode(RgEmpty)
        }
        if (nodes.size == 1) {
            return nodes[0]
        }
        return regexNodesNode(RgConcat, nodes.toArray())
    }

    /// @throws IllegalArgumentException when the pattern is malformed
    func parseRepeat(): RegexNode {
        var atom = parseAtom()
        while (pos < src.size) {
            let c = src[pos]
            if (c == r'*') {
                pos++
                atom = finishQuantifier(atom, RgStar, 0, -1)
            } else if (c == r'+') {
                pos++
                atom = finishQuantifier(atom, RgPlus, 1, -1)
            } else if (c == r'?') {
                pos++
                atom = finishQuantifier(atom, RgQuest, 0, 1)
            } else if (c == r'{') {
                var hasBounds = false
                var minVal: Int64 = 0
                var maxVal: Int64 = -1
                match (tryParseRepeatBounds()) {
                    case Some(pair) =>
                        minVal = pair[0]
                        maxVal = pair[1]
                        hasBounds = true
                    case None => ()
                }
                if (!hasBounds) {
                    break
                }
                atom = finishQuantifier(atom, RgRepeat, minVal, maxVal)
            } else {
                break
            }
        }
        return atom
    }

    /// @throws IllegalArgumentException when a repeat count is invalid
    func tryParseRepeatBounds(): Option<(Int64, Int64)> {
        let saved = pos
        pos++
        if (pos >= src.size) {
            pos = saved
            return None
        }
        if (!regexIsDigit(src[pos])) {
            pos = saved
            return None
        }
        let minVal = parseRepeatNumber()
        if (pos >= src.size) {
            pos = saved
            return None
        }
        if (src[pos] == r'}') {
            pos++
            validateRepeatBounds(minVal, minVal)
            return Some((minVal, minVal))
        }
        if (src[pos] != r',') {
            pos = saved
            return None
        }
        pos++
        if (pos < src.size && src[pos] == r'}') {
            pos++
            validateRepeatBounds(minVal, -1)
            return Some((minVal, -1))
        }
        if (pos >= src.size) {
            pos = saved
            return None
        }
        if (!regexIsDigit(src[pos])) {
            pos = saved
            return None
        }
        let maxVal = parseRepeatNumber()
        if (pos >= src.size || src[pos] != r'}') {
            pos = saved
            return None
        }
        pos++
        validateRepeatBounds(minVal, maxVal)
        return Some((minVal, maxVal))
    }

    func parseRepeatNumber(): Int64 {
        var value: Int64 = 0
        while (pos < src.size) {
            if (!regexIsDigit(src[pos])) {
                break
            }
            if (value <= 1000) {
                value = value * 10 + regexCode(src[pos]) - 48
            }
            pos++
        }
        return value
    }

    /// @throws IllegalArgumentException when a repeat count is out of range
    func validateRepeatBounds(minVal: Int64, maxVal: Int64): Unit {
        if (minVal > 1000 || maxVal > 1000 || (maxVal >= 0 && maxVal < minVal)) {
            throw IllegalArgumentException("invalid repeat count")
        }
    }

    /// @throws IllegalArgumentException when a quantifier is applied twice
    func finishQuantifier(atom: RegexNode, op: RegexOp, minVal: Int64, maxVal: Int64): RegexNode {
        if (regexIsRepeatOp(atom.op)) {
            throw IllegalArgumentException("invalid nested repetition operator")
        }
        if (pos < src.size && src[pos] == r'?') {
            pos++
        }
        let node = regexChildNode(op, atom)
        node.minRepeat = minVal
        node.maxRepeat = maxVal
        return node
    }

    /// @throws IllegalArgumentException when the pattern is malformed
    func parseAtom(): RegexNode {
        let c = src[pos]
        if (c == r'(') {
            return parseGroup()
        }
        if (c == r'[') {
            return parseClass()
        }
        if (c == r'.') {
            pos++
            if (dotAll) {
                return regexOpNode(RgAnyChar)
            }
            return regexOpNode(RgAnyCharNotNL)
        }
        if (c == r'^') {
            pos++
            if (multiLine) {
                return regexOpNode(RgBeginLine)
            }
            return regexOpNode(RgBeginText)
        }
        if (c == r'$') {
            pos++
            if (multiLine) {
                return regexOpNode(RgEndLine)
            }
            return regexOpNode(RgEndText)
        }
        if (c == r'\\') {
            pos++
            return parseEscapeAtom()
        }
        if (c == r'*' || c == r'+' || c == r'?') {
            throw IllegalArgumentException("missing argument to repetition operator")
        }
        pos++
        return regexLiteralRune(c)
    }

    /// @throws IllegalArgumentException when the group is malformed
    func parseGroup(): RegexNode {
        pos++
        if (pos < src.size && src[pos] == r'?') {
            pos++
            return parseGroupAfterQuestion()
        }
        return parseInnerGroup(true)
    }

    /// @throws IllegalArgumentException when the group is malformed
    func parseGroupAfterQuestion(): RegexNode {
        if (pos >= src.size) {
            throw IllegalArgumentException("missing closing )")
        }
        let c = src[pos]
        if (c == r':') {
            pos++
            return parseInnerGroup(false)
        }
        if (c == r'P' || c == r'<') {
            return parseNamedGroup(c)
        }
        if (c == r'i' || c == r'm' || c == r's' || c == r'U' || c == r'-') {
            return parseScopedFlags()
        }
        throw IllegalArgumentException("invalid or unsupported Perl syntax")
    }

    /// @throws IllegalArgumentException when a named capture is malformed
    func parseNamedGroup(first: Rune): RegexNode {
        if (first == r'P') {
            if (pos + 1 >= src.size || src[pos + 1] != r'<') {
                throw IllegalArgumentException("invalid or unsupported Perl syntax")
            }
            pos += 2
        } else {
            pos++
        }
        let start = pos
        while (pos < src.size && src[pos] != r'>') {
            if (!regexIsNameChar(src[pos])) {
                throw IllegalArgumentException("invalid named capture")
            }
            pos++
        }
        if (pos >= src.size || pos == start) {
            throw IllegalArgumentException("invalid named capture")
        }
        pos++
        return parseInnerGroup(true)
    }

    /// @throws IllegalArgumentException when the group is malformed
    func parseInnerGroup(capture: Bool): RegexNode {
        let savedFold = foldCase
        let savedMulti = multiLine
        let savedDot = dotAll
        let inner = parseAlternate()
        if (pos >= src.size || src[pos] != r')') {
            throw IllegalArgumentException("missing closing )")
        }
        pos++
        foldCase = savedFold
        multiLine = savedMulti
        dotAll = savedDot
        if (capture) {
            return regexChildNode(RgCapture, inner)
        }
        return inner
    }

    /// @throws IllegalArgumentException when the flags are malformed
    func parseScopedFlags(): RegexNode {
        var newFold = foldCase
        var newMulti = multiLine
        var newDot = dotAll
        var clearing = false
        while (pos < src.size && src[pos] != r':') {
            let ch = src[pos]
            pos++
            if (ch == r'-') {
                clearing = true
            } else if (ch == r'i') {
                newFold = !clearing
            } else if (ch == r'm') {
                newMulti = !clearing
            } else if (ch == r's') {
                newDot = !clearing
            } else if (ch == r'U') {
                // Ungreedy does not change which strings the generator can produce.
            } else {
                throw IllegalArgumentException("invalid or unsupported Perl syntax")
            }
        }
        if (pos >= src.size) {
            throw IllegalArgumentException("missing closing )")
        }
        pos++
        let outerFold = foldCase
        let outerMulti = multiLine
        let outerDot = dotAll
        foldCase = newFold
        multiLine = newMulti
        dotAll = newDot
        let inner = parseInnerGroup(false)
        foldCase = outerFold
        multiLine = outerMulti
        dotAll = outerDot
        return inner
    }

    func tryParseInlineFlags(): Bool {
        if (pos + 2 >= src.size || src[pos] != r'(' || src[pos + 1] != r'?') {
            return false
        }
        var j = pos + 2
        var sawFlag = false
        while (j < src.size && src[j] != r')') {
            let ch = src[j]
            if (ch == r'i' || ch == r'm' || ch == r's' || ch == r'U' || ch == r'-') {
                sawFlag = true
                j++
            } else {
                return false
            }
        }
        if (!sawFlag || j >= src.size) {
            return false
        }
        var clearing = false
        var newFold = foldCase
        var newMulti = multiLine
        var newDot = dotAll
        for (k in (pos + 2)..j) {
            let ch = src[k]
            if (ch == r'-') {
                clearing = true
            } else if (ch == r'i') {
                newFold = !clearing
            } else if (ch == r'm') {
                newMulti = !clearing
            } else if (ch == r's') {
                newDot = !clearing
            }
        }
        foldCase = newFold
        multiLine = newMulti
        dotAll = newDot
        pos = j + 1
        return true
    }

    /// @throws IllegalArgumentException when the character class is malformed
    func parseClass(): RegexNode {
        pos++
        var negated = false
        if (pos < src.size && src[pos] == r'^') {
            negated = true
            pos++
        }
        let ranges = ArrayList<(Int64, Int64)>()
        var first = true
        var closed = false
        while (pos < src.size) {
            if (src[pos] == r']' && !first) {
                pos++
                closed = true
                break
            }
            first = false
            if (src[pos] == r'[' && pos + 1 < src.size && src[pos + 1] == r':') {
                for (pair in parsePosixClass()) {
                    ranges.add(pair)
                }
                continue
            }
            let item = parseClassItem()
            if (item[1] >= 0 && pos + 1 < src.size && src[pos] == r'-' && src[pos + 1] != r']') {
                pos++
                let endItem = parseClassItem()
                if (endItem[1] < 0) {
                    throw IllegalArgumentException("invalid escape sequence in character class")
                }
                if (item[1] > endItem[1]) {
                    throw IllegalArgumentException("invalid character class range")
                }
                ranges.add((item[1], endItem[1]))
            } else {
                for (pair in item[0]) {
                    ranges.add(pair)
                }
            }
        }
        if (!closed) {
            throw IllegalArgumentException("missing closing ]")
        }
        var merged = mergeRanges(ranges.toArray())
        if (foldCase) {
            merged = mergeRanges(foldAsciiRanges(merged))
        }
        if (negated) {
            merged = complementRanges(merged)
        }
        return regexClassRanges(merged)
    }

    /// @throws IllegalArgumentException when a POSIX class is invalid
    func parsePosixClass(): Array<(Int64, Int64)> {
        pos += 2
        let start = pos
        while (pos + 1 < src.size && !(src[pos] == r':' && src[pos + 1] == r']')) {
            pos++
        }
        if (pos + 1 >= src.size) {
            throw IllegalArgumentException("missing closing ]")
        }
        let name = regexRunesSliceToString(src, start, pos)
        pos += 2
        let ranges = posixClassRanges(name)
        if (ranges.size == 0) {
            throw IllegalArgumentException("invalid character class")
        }
        return ranges
    }

    /// @throws IllegalArgumentException when an escape is invalid
    func parseClassItem(): (Array<(Int64, Int64)>, Int64) {
        let c = src[pos]
        if (c == r'\\') {
            pos++
            return parseClassEscape()
        }
        pos++
        let code = regexCode(c)
        let arr: Array<(Int64, Int64)> = [(code, code)]
        return (arr, code)
    }

    /// @throws IllegalArgumentException when an escape is invalid
    func parseClassEscape(): (Array<(Int64, Int64)>, Int64) {
        if (pos >= src.size) {
            throw IllegalArgumentException("trailing backslash")
        }
        let c = src[pos]
        if (c == r'd' || c == r'D' || c == r's' || c == r'S' || c == r'w' || c == r'W') {
            pos++
            return (perlClassRanges(c), -1)
        }
        if (c == r'p' || c == r'P') {
            pos++
            return (parseUnicodeProp(c == r'P'), -1)
        }
        let code = parseEscapedRune(true)
        let arr: Array<(Int64, Int64)> = [(code, code)]
        return (arr, code)
    }

    /// @throws IllegalArgumentException when an escape is invalid
    func parseEscapeAtom(): RegexNode {
        if (pos >= src.size) {
            throw IllegalArgumentException("trailing backslash")
        }
        let c = src[pos]
        if (c == r'b') {
            pos++
            return regexOpNode(RgWordBoundary)
        }
        if (c == r'B') {
            pos++
            return regexOpNode(RgNoWordBoundary)
        }
        if (c == r'A') {
            pos++
            return regexOpNode(RgBeginText)
        }
        if (c == r'z') {
            pos++
            return regexOpNode(RgEndText)
        }
        if (c == r'Q') {
            pos++
            return parseQuotedLiteral()
        }
        if (c == r'd' || c == r'D' || c == r's' || c == r'S' || c == r'w' || c == r'W') {
            pos++
            return regexClassRanges(perlClassRanges(c))
        }
        if (c == r'p' || c == r'P') {
            pos++
            return regexClassRanges(parseUnicodeProp(c == r'P'))
        }
        let code = parseEscapedRune(false)
        return regexLiteralRune(regexRune(code))
    }

    func parseQuotedLiteral(): RegexNode {
        let runes = ArrayList<Rune>()
        while (pos < src.size) {
            if (src[pos] == r'\\' && pos + 1 < src.size && src[pos + 1] == r'E') {
                pos += 2
                break
            }
            runes.add(src[pos])
            pos++
        }
        if (runes.size == 0) {
            return regexOpNode(RgEmpty)
        }
        if (runes.size == 1) {
            return regexLiteralRune(runes[0])
        }
        let arr = Array<Rune>(runes.size, repeat: r' ')
        for (i in 0..runes.size) {
            arr[i] = runes[i]
        }
        return RegexNode(op: RgLiteral, runes: arr)
    }

    /// @throws IllegalArgumentException when an escape is invalid
    func parseEscapedRune(inClass: Bool): Int64 {
        let c = src[pos]
        pos++
        if (c == r'a') {
            return 7
        }
        if (c == r'f') {
            return 12
        }
        if (c == r't') {
            return 9
        }
        if (c == r'n') {
            return 10
        }
        if (c == r'r') {
            return 13
        }
        if (c == r'v') {
            return 11
        }
        if (c == r'b' && inClass) {
            return 8
        }
        if (c == r'x') {
            return parseHexEscape()
        }
        if (c >= r'0' && c <= r'7') {
            return parseOctalEscape(c)
        }
        let code = regexCode(c)
        if (code >= 128 || regexIsAsciiAlnum(c)) {
            throw IllegalArgumentException("invalid escape sequence")
        }
        return code
    }

    /// @throws IllegalArgumentException when a hex escape is invalid
    func parseHexEscape(): Int64 {
        if (pos < src.size && src[pos] == r'{') {
            pos++
            let start = pos
            var value: Int64 = 0
            while (pos < src.size && src[pos] != r'}') {
                let digit = regexHexValue(src[pos])
                if (digit < 0) {
                    throw IllegalArgumentException("invalid escape sequence")
                }
                value = value * 16 + digit
                if (value > 0x10FFFF) {
                    throw IllegalArgumentException("invalid escape sequence")
                }
                pos++
            }
            if (pos >= src.size || pos == start) {
                throw IllegalArgumentException("invalid escape sequence")
            }
            pos++
            if (value >= 0xD800 && value <= 0xDFFF) {
                throw IllegalArgumentException("invalid escape sequence")
            }
            return value
        }
        if (pos + 1 >= src.size) {
            throw IllegalArgumentException("invalid escape sequence")
        }
        let high = regexHexValue(src[pos])
        let low = regexHexValue(src[pos + 1])
        if (high < 0 || low < 0) {
            throw IllegalArgumentException("invalid escape sequence")
        }
        pos += 2
        return high * 16 + low
    }

    /// @throws IllegalArgumentException when an octal escape is invalid
    func parseOctalEscape(first: Rune): Int64 {
        var value = regexCode(first) - 48
        var digits = 1
        while (digits < 3 && pos < src.size && regexIsOctal(src[pos])) {
            value = value * 8 + regexCode(src[pos]) - 48
            pos++
            digits++
        }
        if (first != r'0' && digits < 2) {
            throw IllegalArgumentException("invalid escape sequence")
        }
        return value
    }

    /// @throws IllegalArgumentException when a Unicode class is invalid or unsupported
    func parseUnicodeProp(negated: Bool): Array<(Int64, Int64)> {
        var name = ""
        if (pos < src.size && src[pos] == r'{') {
            pos++
            let start = pos
            while (pos < src.size && src[pos] != r'}') {
                pos++
            }
            if (pos >= src.size || pos == start) {
                throw IllegalArgumentException("invalid escape sequence")
            }
            name = regexRunesSliceToString(src, start, pos)
            pos++
        } else {
            if (pos >= src.size) {
                throw IllegalArgumentException("invalid escape sequence")
            }
            name = src[pos].toString()
            pos++
        }
        let ranges = unicodePropRanges(name)
        if (ranges.size == 0) {
            throw IllegalArgumentException("invalid or unsupported Unicode class")
        }
        if (negated) {
            return complementRanges(ranges)
        }
        return mergeRanges(ranges)
    }
}

func regexReserveLiteral(runes: Array<Rune>): Int64 {
    var total = 0
    for (c in runes) {
        total += regexRuneUtf8Len(regexCode(c))
    }
    return total
}

func regexReserve(node: RegexNode): Int64 {
    match (node.op) {
        case RgLiteral => return regexReserveLiteral(node.runes)
        case RgCharClass =>
            if (node.runes.size == 0) {
                return 0
            }
            let end = regexCode(node.runes[node.runes.size - 1])
            if (end == 0x10FFFF) {
                for (ch in regexAllChars()) {
                    if (regexRangesContain(node.runes, regexCode(ch))) {
                        return 1
                    }
                }
            }
            return regexRuneUtf8Len(end)
        case RgAnyCharNotNL => return 1
        case RgAnyChar => return 1
        case RgCapture => return regexReserve(node.subs[0])
        case RgPlus => return regexReserve(node.subs[0])
        case RgRepeat => return node.minRepeat * regexReserve(node.subs[0])
        case RgConcat =>
            var total = 0
            for (sub in node.subs) {
                total += regexReserve(sub)
            }
            return total
        case RgAlternate =>
            var smallest = regexReserve(node.subs[0])
            for (i in 1..node.subs.size) {
                let value = regexReserve(node.subs[i])
                if (smallest > value) {
                    smallest = value
                }
            }
            return smallest
        case _ => return 0
    }
}

func regexAllChars(): Array<Rune> {
    return REGEX_ALL_CHARS.toRuneArray()
}

func regexRangesContain(ranges: Array<Rune>, code: Int64): Bool {
    var i = 0
    while (i < ranges.size) {
        let lo = regexCode(ranges[i])
        let hi = regexCode(ranges[i + 1])
        if (lo <= code && code <= hi) {
            return true
        }
        i += 2
    }
    return false
}

func regexRangeSize(lo: Int64, hi: Int64): Int64 {
    var count = hi - lo + 1
    let surrogateStart = 0xD800
    let surrogateEnd = 0xE000
    if (hi >= surrogateStart && lo < surrogateEnd) {
        let start = if (lo > surrogateStart) { lo } else { surrogateStart }
        let endExclusive = if (hi + 1 < surrogateEnd) { hi + 1 } else { surrogateEnd }
        let surrogates = endExclusive - start
        if (surrogates > 0) {
            count = count - surrogates
        }
    }
    return count
}

func regexGenerateClass(f: Faker, ranges: Array<Rune>): String {
    if (ranges.size == 0) {
        return ""
    }
    var i = 0
    while (i < ranges.size) {
        let hi = regexCode(ranges[i + 1])
        if (hi == 0x10FFFF) {
            let chars = ArrayList<Rune>()
            for (ch in regexAllChars()) {
                if (regexRangesContain(ranges, regexCode(ch))) {
                    chars.add(ch)
                }
            }
            if (chars.size > 0) {
                return chars[f.nextIndex(chars.size)].toString()
            }
            break
        }
        i += 2
    }
    var size: Int64 = 0
    var j = 0
    while (j < ranges.size) {
        size += regexRangeSize(regexCode(ranges[j]), regexCode(ranges[j + 1]))
        j += 2
    }
    if (size <= 0) {
        return ""
    }
    var remaining = f.nextIndex(size)
    var chosen: Int64 = 0
    var k = 0
    while (k < ranges.size) {
        let lo = regexCode(ranges[k])
        let hi = regexCode(ranges[k + 1])
        let gap = regexRangeSize(lo, hi)
        if (remaining < gap) {
            chosen = lo + remaining
            if (lo < 0xE000 && chosen >= 0xD800) {
                chosen += 0xE000 - (if (lo > 0xD800) { lo } else { 0xD800 })
            }
            break
        }
        remaining -= gap
        k += 2
    }
    return regexRune(chosen).toString()
}

func regexGenerateAny(f: Faker): String {
    let chars = regexAllChars()
    return chars[f.nextIndex(chars.size)].toString()
}

func regexGenerateRepeat(f: Faker, sub: RegexNode, mandatory: Int64, optional: Int64, limit: Int64): String {
    let size = regexReserve(sub)
    let sb = StringBuilder()
    var used = 0
    let total = mandatory + optional
    for (i in 0..total) {
        var left = limit - used
        if (i < mandatory) {
            left -= (mandatory - 1 - i) * size
        } else if (left < size) {
            break
        }
        let piece = regexGenerateNode(f, sub, left)
        sb.append(piece)
        used += piece.size
    }
    return sb.toString()
}

func regexGenerateConcat(f: Faker, subs: Array<RegexNode>, limit: Int64): String {
    if (subs.size == 1) {
        return regexGenerateNode(f, subs[0], limit)
    }
    var reserved = 0
    for (rs in subs) {
        reserved += regexReserve(rs)
    }
    let sb = StringBuilder()
    var used = 0
    for (rs in subs) {
        reserved -= regexReserve(rs)
        let piece = regexGenerateNode(f, rs, limit - used - reserved)
        sb.append(piece)
        used += piece.size
    }
    return sb.toString()
}

func regexGenerateAlternate(f: Faker, subs: Array<RegexNode>, limit: Int64): String {
    let fitting = ArrayList<RegexNode>()
    for (rs in subs) {
        if (regexReserve(rs) <= limit) {
            fitting.add(rs)
        }
    }
    if (fitting.size == 0) { fitting.add(subs[0]) }
    let picked = fitting[f.nextIndex(fitting.size)]
    return regexGenerateNode(f, picked, limit)
}

/// @throws IllegalArgumentException when the length limit is exhausted
func regexGenerateNode(f: Faker, node: RegexNode, limit: Int64): String {
    if (limit < 0) {
        throw IllegalArgumentException("Length limit reached when generating output")
    }
    match (node.op) {
        case RgEmpty => return ""
        case RgLiteral => return regexRunesSliceToString(node.runes, 0, node.runes.size)
        case RgCharClass => return regexGenerateClass(f, node.runes)
        case RgAnyCharNotNL => return regexGenerateAny(f)
        case RgAnyChar => return regexGenerateAny(f)
        case RgBeginLine => return ""
        case RgEndLine => return ""
        case RgBeginText => return ""
        case RgEndText => return ""
        case RgWordBoundary => return ""
        case RgNoWordBoundary => return ""
        case RgCapture => return regexGenerateNode(f, node.subs[0], limit)
        case RgStar =>
            let count = f.number(0, 10)
            return regexGenerateRepeat(f, node.subs[0], 0, count, limit)
        case RgPlus =>
            let count = f.number(1, 10) - 1
            return regexGenerateRepeat(f, node.subs[0], 1, count, limit)
        case RgQuest =>
            let count = f.number(0, 1)
            return regexGenerateRepeat(f, node.subs[0], 0, count, limit)
        case RgRepeat =>
            var most = node.maxRepeat
            if (most < 0) {
                most = node.minRepeat + 10
            }
            var extra = 0
            if (most > node.minRepeat) {
                extra = f.nextIndex(most - node.minRepeat + 1)
            }
            return regexGenerateRepeat(f, node.subs[0], node.minRepeat, extra, limit)
        case RgConcat => return regexGenerateConcat(f, node.subs, limit)
        case RgAlternate => return regexGenerateAlternate(f, node.subs, limit)
    }
}

func regexMaxLimit(pattern: String, node: RegexNode): Int64 {
    let byPattern = pattern.size * 100
    let reserved = regexReserve(node)
    if (byPattern > reserved) {
        return byPattern
    }
    return reserved
}

func tryParseRegex(pattern: String): Option<RegexNode> {
    try {
        return Some(RegexParser(pattern).parse())
    } catch (e: IllegalArgumentException) {
        return None
    }
}

func regexGeneratePattern(f: Faker, pattern: String): String {
    let node = match (tryParseRegex(pattern)) {
        case Some(value) => value
        case None => return "Could not parse regex string"
    }
    let limit = regexMaxLimit(pattern, node)
    return regexGenerateNode(f, node, limit)
}

extend Faker {
    /// Upstream `Regex`: generates a string matching [pattern] (RE2 syntax).
    /// Invalid patterns return "Could not parse regex string" like upstream.
    ///
    /// @throws IllegalArgumentException when the internal length safety net is hit
    public func regex(pattern: String): String {
        return regexGeneratePattern(this, pattern)
    }
}
