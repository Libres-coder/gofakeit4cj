package gofakeit4cj

import std.collection.*

// Upper-case (left) and lower-case (right) ASCII hex digit tables used by the
// internet / colour helpers.
let HEX_LOWER: Array<String> = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f"]
let HEX_UPPER: Array<String> = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "A", "B", "C", "D", "E", "F"]
let ALNUM: Array<String> = [
    "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
    "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
    "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
    "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
    "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"
]
let LETTERS_LOWER: Array<String> = [
    "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
    "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"
]

extend Faker {
    /// Returns one random lower-case ASCII letter ("a" - "z").
    public func letter(): String {
        return LETTERS_LOWER[nextIndex(LETTERS_LOWER.size)]
    }

    /// Returns [count] random lower-case ASCII letters.
    public func letterN(count: Int64): String {
        if (count <= 0) {
            return ""
        }
        let sb = StringBuilder(count)
        for (_ in 0..count) {
            sb.append(Rune(UInt32(97) + UInt32(rng.nextInt64(26))))
        }
        return sb.toString()
    }

    /// Returns a random ASCII letter, upper-case when [upper] is true.
    public func letterCase(upper: Bool): String {
        if (upper) {
            return Rune(UInt32(65) + UInt32(rng.nextInt64(26))).toString()
        }
        return letter()
    }

    /// Generates a random string of ASCII letters and digits.
    public func randomString(length: Int64): String {
        if (length <= 0) {
            return ""
        }
        let sb = StringBuilder(length)
        for (_ in 0..length) {
            sb.append(ALNUM[nextIndex(ALNUM.size)])
        }
        return sb.toString()
    }

    /// Picks one random entry from [list].
    public func randomString(list: Array<String>): String {
        if (list.size == 0) {
            return ""
        }
        return list[nextIndex(list.size)]
    }

    /// Builds a string of [length] characters, each picked from [chars].
    public func randomStringFrom(chars: Array<String>, length: Int64): String {
        if (chars.size == 0 || length <= 0) {
            return ""
        }
        let sb = StringBuilder(length)
        for (_ in 0..length) {
            sb.append(chars[nextIndex(chars.size)])
        }
        return sb.toString()
    }

    /// Replaces every '?' in [pattern] with a random lower-case ASCII letter.
    public func lexify(pattern: String): String {
        if (pattern.size == 0) {
            return ""
        }
        let sb = StringBuilder(pattern.size)
        for (c in pattern.runes()) {
            if (c == r'?') {
                sb.append(Rune(UInt32(97) + UInt32(rng.nextInt64(26))))
            } else {
                sb.append(c)
            }
        }
        return sb.toString()
    }

    /// Replaces every '#' in [pattern] with a random decimal digit.
    public func numerify(pattern: String): String {
        if (pattern.size == 0) {
            return ""
        }
        let sb = StringBuilder(pattern.size)
        for (c in pattern.runes()) {
            if (c == r'#') {
                sb.append(Rune(UInt32(48) + UInt32(rng.nextInt64(10))))
            } else {
                sb.append(c)
            }
        }
        return sb.toString()
    }

    /// Replaces '#' with random digits and '?' with random lower-case letters.
    public func bothify(pattern: String): String {
        if (pattern.size == 0) {
            return ""
        }
        let sb = StringBuilder(pattern.size)
        for (c in pattern.runes()) {
            if (c == r'#') {
                sb.append(Rune(UInt32(48) + UInt32(rng.nextInt64(10))))
            } else if (c == r'?') {
                sb.append(Rune(UInt32(97) + UInt32(rng.nextInt64(26))))
            } else {
                sb.append(c)
            }
        }
        return sb.toString()
    }

    /// Returns a randomly shuffled copy of [value] (UTF-8 aware).
    public func shuffleString(value: String): String {
        if (value.size == 0) {
            return ""
        }
        let chars = ArrayList<Rune>()
        for (c in value.runes()) {
            chars.add(c)
        }
        var i = chars.size - 1
        while (i > 0) {
            let j = rng.nextInt64(i + 1)
            let tmp = chars[i]
            chars[i] = chars[j]
            chars[j] = tmp
            i--
        }
        let sb = StringBuilder(value.size)
        for (c in chars) {
            sb.append(c)
        }
        return sb.toString()
    }

    /// Returns a random hex digit ("0"-"9", "a"-"f").
    public func hexDigit(): String {
        return HEX_LOWER[nextIndex(HEX_LOWER.size)]
    }

    /// Returns a random IPv4-mapped UUID (version 4, RFC 4122 variant).
    public func uuid(): String {
        let sb = StringBuilder(36)
        for (i in 0..36) {
            if (i == 8 || i == 13 || i == 18 || i == 23) {
                sb.append("-")
            } else if (i == 14) {
                sb.append("4")
            } else if (i == 19) {
                sb.append(HEX_LOWER[rng.nextInt64(4) + 8])
            } else {
                sb.append(HEX_LOWER[rng.nextInt64(16)])
            }
        }
        return sb.toString()
    }

    /// Returns the given [value] with the first character upper-cased.
    public func capitalize(value: String): String {
        if (value.size == 0) {
            return ""
        }
        let sb = StringBuilder(value.size)
        var first = true
        for (c in value.runes()) {
            if (first) {
                first = false
                if (c >= r'a' && c <= r'z') {
                    sb.append(Rune(UInt32(c) - UInt32(32)))
                    continue
                }
            }
            sb.append(c)
        }
        return sb.toString()
    }
}

/// Converts ASCII upper-case letters in [value] to lower-case (other runes are kept).
func asciiLower(value: String): String {
    if (value.size == 0) {
        return ""
    }
    let sb = StringBuilder(value.size)
    for (c in value.runes()) {
        if (c >= r'A' && c <= r'Z') {
            sb.append(Rune(UInt32(c) + UInt32(32)))
        } else {
            sb.append(c)
        }
    }
    return sb.toString()
}
