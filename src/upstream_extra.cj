package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.sort.sort
import std.time.DateTime

// Upstream gofakeit extra helpers (batch 5):
// ShuffleAnySlice, RandomMapKey, Categories, Teams, ProductISBN, PastDate, FutureDate.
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

extend Faker {
    // ------------------------------------------------------------------
    // misc.go
    // ------------------------------------------------------------------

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

    /// Upstream `Teams`: distributes [people] as evenly as possible across [teamNames].
    /// The input [people] array is not modified. When [teamNames] is empty the result is empty.
    public func teams(people: Array<String>, teamNames: Array<String>): HashMap<String, Array<String>> {
        let result = HashMap<String, Array<String>>()
        if (teamNames.size == 0) {
            return result
        }
        let shuffled = people.clone()
        if (shuffled.size > 1) {
            shuffleStrings(shuffled)
        }
        for (i in 0..teamNames.size) {
            let base = shuffled.size / teamNames.size
            let remainder = shuffled.size % teamNames.size
            let numPer = base + (if (i < remainder) { 1 } else { 0 })
            let members = ArrayList<String>()
            for (offset in 0..numPer) {
                members.add(shuffled[i * base + (if (i < remainder) { i } else { remainder }) + offset])
            }
            result.add(teamNames[i], members.toArray())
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
