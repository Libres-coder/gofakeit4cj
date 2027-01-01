package gofakeit4cj

import std.collection.ArrayList

// Go time layout helpers for the date, daterange, time and timerange lookups.
// The Java-to-Go token conversion mirrors upstream datetime.go; the formatter
// and parser implement the Go reference-layout subset needed by those lookups.

let JAVA_LAYOUT_TOKENS: Array<(String, String)> = [
    ("SSSSSSSSS", "000000000"), ("SSSSSSSS", "00000000"), ("SSSSSSS", "0000000"),
    ("SSSSSS", "000000"), ("SSSSS", "00000"), ("zz:zz", "Z07:00"), ("SSSS", "0000"),
    ("zzzz", "Z0700"), ("yyyy", "2006"), ("MMMM", "January"), ("EEEE", "Monday"),
    ("SSS", "000"), ("ddd", "_2"), ("MMM", "Jan"), ("EEE", "Mon"), ("XXX", "Z07:00"),
    ("zzz", "MST"), ("SS", "00"), ("EE", "Mon"), ("XX", "Z0700"), ("HH", "15"),
    ("hh", "03"), ("mm", "04"), ("ss", "05"), ("yy", "06"), ("aa", "PM"), ("ZZ", "-0700"),
    ("dd", "02"), ("MM", "01"), ("d", "2"), ("H", "15"), ("h", "3"), ("m", "4"),
    ("s", "5"), ("y", "06"), ("a", "pm"), ("M", "1"), ("Z", "-07"), ("z", "MST"),
    ("E", "Mon"), ("S", "0"), ("X", "Z07")
]

let GO_LAYOUT_TOKENS: Array<(String, String)> = [
    ("-07:00:00", "zoneColon6"), ("Z07:00:00", "zoneZColon6"), ("January", "monthLong"),
    ("-070000", "zone6"), ("Z070000", "zoneZ6"), ("Monday", "weekdayLong"),
    ("-07:00", "zoneColon"), ("Z07:00", "zoneZColon"), ("2006", "year4"),
    ("-0700", "zone4"), ("Z0700", "zoneZ4"), ("002", "yday3"), ("__2", "ydaySpace"),
    ("Jan", "monthShort"), ("Mon", "weekdayShort"), ("MST", "zoneName"),
    ("_2", "daySpace"), ("-07", "zone2"), ("Z07", "zoneZ2"), ("01", "month2"),
    ("02", "day2"), ("03", "hour12"), ("04", "minute2"), ("05", "second2"),
    ("06", "year2"), ("15", "hour24"), ("PM", "pmUpper"), ("pm", "pmLower"),
    ("1", "month"), ("2", "day"),
    ("3", "hour12n"), ("4", "minute"), ("5", "second")
]

let MONTH_SHORT_NAMES: Array<String> = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
let WEEKDAY_SHORT_NAMES: Array<String> = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

let ANSIC_LAYOUT: String = "Mon Jan _2 15:04:05 2006"
let UNIX_DATE_LAYOUT: String = "Mon Jan _2 15:04:05 MST 2006"
let RUBY_DATE_LAYOUT: String = "Mon Jan 02 15:04:05 -0700 2006"
let RFC822_LAYOUT: String = "02 Jan 06 15:04 MST"
let RFC822Z_LAYOUT: String = "02 Jan 06 15:04 -0700"
let RFC850_LAYOUT: String = "Monday, 02-Jan-06 15:04:05 MST"
let RFC1123_LAYOUT: String = "Mon, 02 Jan 2006 15:04:05 MST"
let RFC1123Z_LAYOUT: String = "Mon, 02 Jan 2006 15:04:05 -0700"
let RFC3339_LAYOUT: String = "2006-01-02T15:04:05Z07:00"
let RFC3339_NANO_LAYOUT: String = "2006-01-02T15:04:05.999999999Z07:00"

class LayoutDateTime {
    var year: Int64
    var month: Int64
    var day: Int64
    var hour: Int64
    var minute: Int64
    var second: Int64
    var nano: Int64
    var offset: Int64

    init(year!: Int64 = 0, month!: Int64 = 1, day!: Int64 = 1, hour!: Int64 = 0, minute!: Int64 = 0, second!: Int64 = 0, nano!: Int64 = 0, offset!: Int64 = 0) {
        this.year = year
        this.month = month
        this.day = day
        this.hour = hour
        this.minute = minute
        this.second = second
        this.nano = nano
        this.offset = offset
    }
}

func layoutAsciiLetter(value: Byte): Bool {
    return (value >= b'a' && value <= b'z') || (value >= b'A' && value <= b'Z')
}

func layoutStartsWithAt(bytes: Array<Byte>, pos: Int64, text: String): Bool {
    let part = text.toArray()
    if (pos < 0 || pos + part.size > bytes.size) {
        return false
    }
    for (i in 0..part.size) {
        if (bytes[pos + i] != part[i]) {
            return false
        }
    }
    return true
}

func layoutSliceString(bytes: Array<Byte>, from: Int64, to: Int64): String {
    if (from >= to) {
        return ""
    }
    let part = Array<Byte>(to - from, repeat: 0u8)
    for (i in from..to) {
        part[i - from] = bytes[i]
    }
    return String.fromUtf8(part)
}

func layoutAppendText(out: ArrayList<Byte>, text: String): Unit {
    for (b in text.toArray()) {
        out.add(b)
    }
}

func javaTokenLayout(word: String): ?String {
    for (pair in JAVA_LAYOUT_TOKENS) {
        if (pair[0] == word) {
            return Some(pair[1])
        }
    }
    return None
}

func javaWordLayout(bytes: Array<Byte>, start: Int64, end: Int64): String {
    let word = layoutSliceString(bytes, start, end)
    let wordBytes = word.toArray()
    if (wordBytes[0] == b'S' && (wordBytes.size == 1 || wordBytes[1] != b'S') && (start == 0 || (bytes[start - 1] != b'.' && bytes[start - 1] != b','))) {
        return word
    }
    match (javaTokenLayout(word)) {
        case Some(layout) =>
            if (word == "Z" && layoutStartsWithAt(bytes, end, "07")) {
                return word
            }
            return layout
        case None => ()
    }
    let sb = StringBuilder()
    var complete = true
    var repeated = false
    var i = 0
    while (i < wordBytes.size) {
        if (wordBytes[i] == b'T' && i > 0 && wordBytes[i - 1] == b'd' && i + 1 < wordBytes.size && (wordBytes[i + 1] == b'H' || wordBytes[i + 1] == b'h')) {
            sb.append("T")
            i = i + 1
            continue
        }
        var next = i + 1
        while (next < wordBytes.size && wordBytes[next] == wordBytes[i]) {
            next = next + 1
        }
        let run = layoutSliceString(wordBytes, i, next)
        match (javaTokenLayout(run)) {
            case Some(layout) =>
                sb.append(layout)
                if (next - i > 1) {
                    repeated = true
                }
            case None =>
                complete = false
                break
        }
        i = next
    }
    if (!complete || !repeated) {
        return word
    }
    return sb.toString()
}

func javaAppendQuoted(out: ArrayList<Byte>, bytes: Array<Byte>, start: Int64): Int64 {
    var i = start
    if (i + 1 < bytes.size && bytes[i + 1] == b'\'') {
        out.add(b'\'')
        return i + 2
    }
    i = i + 1
    while (i < bytes.size) {
        if (bytes[i] == b'\'') {
            if (i + 1 < bytes.size && bytes[i + 1] == b'\'') {
                out.add(b'\'')
                i = i + 2
                continue
            }
            return i + 1
        }
        out.add(bytes[i])
        i = i + 1
    }
    return i
}

func javaDateTimeFormatToGolangFormat(format: String): String {
    let bytes = format.toArray()
    let out = ArrayList<Byte>()
    var i = 0
    while (i < bytes.size) {
        let c = bytes[i]
        if (c == b'\'') {
            i = javaAppendQuoted(out, bytes, i)
            continue
        }
        if (!layoutAsciiLetter(c)) {
            out.add(c)
            i = i + 1
            continue
        }
        var end = i + 1
        while (end < bytes.size && layoutAsciiLetter(bytes[end])) {
            end = end + 1
        }
        if (end - i > 2 && end - 2 < bytes.size && bytes[end - 2] == b'z' && bytes[end - 1] == b'z' && layoutStartsWithAt(bytes, end, ":zz") && (end + 3 == bytes.size || !layoutAsciiLetter(bytes[end + 3]))) {
            let prefix = javaWordLayout(bytes, i, end - 2)
            if (prefix != layoutSliceString(bytes, i, end - 2)) {
                layoutAppendText(out, prefix)
                layoutAppendText(out, "Z07:00")
                i = end + 3
                continue
            }
        }
        if (layoutStartsWithAt(bytes, i, "zz:zz") && (i + 5 == bytes.size || !layoutAsciiLetter(bytes[i + 5]))) {
            layoutAppendText(out, "Z07:00")
            i = i + 5
            continue
        }
        layoutAppendText(out, javaWordLayout(bytes, i, end))
        i = end
    }
    return String.fromUtf8(out.toArray())
}

func layoutTokenAt(bytes: Array<Byte>, pos: Int64): (String, Int64) {
    if (bytes[pos] == b'.' || bytes[pos] == b',') {
        var i = pos + 1
        if (i < bytes.size && (bytes[i] == b'0' || bytes[i] == b'9')) {
            let digit = bytes[i]
            while (i < bytes.size && bytes[i] == digit && i - pos <= 9) {
                i = i + 1
            }
            if (digit == b'0') {
                return ("frac0", i - pos)
            }
            return ("frac9", i - pos)
        }
    }
    for (pair in GO_LAYOUT_TOKENS) {
        if (layoutStartsWithAt(bytes, pos, pair[0])) {
            return (pair[1], pair[0].size)
        }
    }
    return ("", 0)
}

func layoutWeekdayIndex(dayNumber: Int64): Int64 {
    let index = (dayNumber + 3) % 7
    if (index < 0) {
        return index + 7
    }
    return index
}

func layoutDayOfYear(year: Int64, month: Int64, day: Int64): Int64 {
    var total = day
    for (m in 1..month) {
        total = total + daysInMonthOf(year, m)
    }
    return total
}

func layoutFractionDigits(nano: Int64): String {
    let text = pad9(nano)
    return text
}

func pad9(value: Int64): String {
    let text = value.toString()
    if (text.size >= 9) {
        return text
    }
    let sb = StringBuilder(9)
    for (_ in 0..(9 - text.size)) {
        sb.append("0")
    }
    sb.append(text)
    return sb.toString()
}

func layoutFormatToken(out: ArrayList<Byte>, kind: String, length: Int64, dt: LayoutDateTime, dayNumber: Int64, separator: Byte): Unit {
    let hour12 = dt.hour % 12
    match (kind) {
        case "year4" => layoutAppendText(out, pad4(dt.year))
        case "year2" => layoutAppendText(out, pad2(dt.year % 100))
        case "month2" => layoutAppendText(out, pad2(dt.month))
        case "month" => layoutAppendText(out, dt.month.toString())
        case "monthLong" => layoutAppendText(out, MONTH_NAMES[dt.month - 1])
        case "monthShort" => layoutAppendText(out, MONTH_SHORT_NAMES[dt.month - 1])
        case "day2" => layoutAppendText(out, pad2(dt.day))
        case "day" => layoutAppendText(out, dt.day.toString())
        case "daySpace" => layoutAppendText(out, if (dt.day < 10) { " ${dt.day}" } else { dt.day.toString() })
        case "weekdayLong" => layoutAppendText(out, WEEKDAY_NAMES[layoutWeekdayIndex(dayNumber)])
        case "weekdayShort" => layoutAppendText(out, WEEKDAY_SHORT_NAMES[layoutWeekdayIndex(dayNumber)])
        case "hour24" => layoutAppendText(out, pad2(dt.hour))
        case "hour12" => layoutAppendText(out, pad2(if (hour12 == 0) { 12 } else { hour12 }))
        case "hour12n" => layoutAppendText(out, (if (hour12 == 0) { 12 } else { hour12 }).toString())
        case "minute2" => layoutAppendText(out, pad2(dt.minute))
        case "minute" => layoutAppendText(out, dt.minute.toString())
        case "second2" => layoutAppendText(out, pad2(dt.second))
        case "second" => layoutAppendText(out, dt.second.toString())
        case "yday3" => layoutAppendText(out, pad3(layoutDayOfYear(dt.year, dt.month, dt.day)))
        case "ydaySpace" => layoutAppendText(out, pad3Space(layoutDayOfYear(dt.year, dt.month, dt.day)))
        case "pmUpper" => layoutAppendText(out, if (dt.hour < 12) { "AM" } else { "PM" })
        case "pmLower" => layoutAppendText(out, if (dt.hour < 12) { "am" } else { "pm" })
        case "frac0" =>
            out.add(separator)
            layoutAppendText(out, layoutFractionDigits(dt.nano)[0..(length - 1)])
        case "frac9" =>
            let digits = layoutFractionDigits(dt.nano)[0..(length - 1)]
            let trimmed = layoutTrimRightZeros(digits)
            if (trimmed != "") {
                out.add(separator)
                layoutAppendText(out, trimmed)
            }
        case "zoneName" => layoutAppendText(out, "UTC")
        case "zone4" => layoutAppendText(out, "+0000")
        case "zoneColon" => layoutAppendText(out, "+00:00")
        case "zone6" => layoutAppendText(out, "+000000")
        case "zoneColon6" => layoutAppendText(out, "+00:00:00")
        case "zone2" => layoutAppendText(out, "+00")
        case "zoneZ4" => layoutAppendText(out, "Z")
        case "zoneZColon" => layoutAppendText(out, "Z")
        case "zoneZ6" => layoutAppendText(out, "Z")
        case "zoneZColon6" => layoutAppendText(out, "Z")
        case "zoneZ2" => layoutAppendText(out, "Z")
        case _ => ()
    }
}

func pad3Space(value: Int64): String {
    let text = value.toString()
    if (text.size >= 3) {
        return text
    }
    let sb = StringBuilder(3)
    for (_ in 0..(3 - text.size)) {
        sb.append(" ")
    }
    sb.append(text)
    return sb.toString()
}

func layoutTrimRightZeros(text: String): String {
    var end = text.size
    while (end > 0 && text[end - 1] == b'0') {
        end = end - 1
    }
    if (end == 0) {
        return ""
    }
    return text[0..end]
}

func layoutFormatDateTime(dt: LayoutDateTime, layout: String): String {
    let bytes = layout.toArray()
    let out = ArrayList<Byte>()
    let dayNumber = daysFromCivil(dt.year, dt.month, dt.day)
    var i = 0
    while (i < bytes.size) {
        let (kind, length) = layoutTokenAt(bytes, i)
        if (kind == "") {
            out.add(bytes[i])
            i = i + 1
            continue
        }
        layoutFormatToken(out, kind, length, dt, dayNumber, bytes[i])
        i = i + length
    }
    return String.fromUtf8(out.toArray())
}

func layoutReadNumber(bytes: Array<Byte>, pos: Int64, minDigits: Int64, maxDigits: Int64): (Int64, Int64) {
    var count = 0
    var value = 0
    while (pos + count < bytes.size && count < maxDigits) {
        let b = bytes[pos + count]
        if (b < b'0' || b > b'9') {
            break
        }
        value = value * 10 + Int64(b) - 48
        count = count + 1
    }
    if (count < minDigits) {
        return (-1, pos)
    }
    return (value, pos + count)
}

func layoutMatchNames(bytes: Array<Byte>, pos: Int64, names: Array<String>): (Int64, Int64) {
    for (i in 0..names.size) {
        if (layoutStartsWithAt(bytes, pos, names[i])) {
            return (i, pos + names[i].size)
        }
    }
    return (-1, pos)
}

func layoutParseZone(bytes: Array<Byte>, pos: Int64, kind: String): (Int64, Int64) {
    let allowZ = kind == "zoneZ4" || kind == "zoneZColon" || kind == "zoneZ6" || kind == "zoneZColon6" || kind == "zoneZ2"
    if (allowZ && pos < bytes.size && bytes[pos] == b'Z') {
        return (0, pos + 1)
    }
    if (pos >= bytes.size) {
        return (0, -1)
    }
    var sign = 1
    if (bytes[pos] == b'+') {
        sign = 1
    } else if (bytes[pos] == b'-') {
        sign = -1
    } else {
        return (0, -1)
    }
    var cursor = pos + 1
    let (hours, afterHours) = layoutReadNumber(bytes, cursor, 2, 2)
    if (hours < 0) {
        return (0, -1)
    }
    cursor = afterHours
    var minutes: Int64 = 0
    var seconds: Int64 = 0
    let hasColon = kind == "zoneColon" || kind == "zoneColon6" || kind == "zoneZColon" || kind == "zoneZColon6"
    let hasMinutes = hasColon || kind == "zone4" || kind == "zone6" || kind == "zoneZ4" || kind == "zoneZ6"
    let hasSeconds = kind == "zone6" || kind == "zoneColon6" || kind == "zoneZ6" || kind == "zoneZColon6"
    if (hasMinutes) {
        if (hasColon) {
            if (cursor >= bytes.size || bytes[cursor] != b':') {
                return (0, -1)
            }
            cursor = cursor + 1
        }
        let (parsedMinutes, afterMinutes) = layoutReadNumber(bytes, cursor, 2, 2)
        if (parsedMinutes < 0) {
            return (0, -1)
        }
        minutes = parsedMinutes
        cursor = afterMinutes
    }
    if (hasSeconds) {
        if (hasColon) {
            if (cursor >= bytes.size || bytes[cursor] != b':') {
                return (0, -1)
            }
            cursor = cursor + 1
        }
        let (parsedSeconds, afterSeconds) = layoutReadNumber(bytes, cursor, 2, 2)
        if (parsedSeconds < 0) {
            return (0, -1)
        }
        seconds = parsedSeconds
        cursor = afterSeconds
    }
    if (hours > 23 || minutes > 59 || seconds > 59) {
        return (0, -1)
    }
    return (sign * (hours * 3600 + minutes * 60 + seconds), cursor)
}

func layoutParseFraction(bytes: Array<Byte>, pos: Int64, fixed: Bool): (Int64, Int64) {
    if (pos < bytes.size && (bytes[pos] == b'.' || bytes[pos] == b',')) {
        var cursor = pos + 1
        var digits: Int64 = 0
        var count = 0
        while (cursor < bytes.size && count < 9) {
            let b = bytes[cursor]
            if (b < b'0' || b > b'9') {
                break
            }
            digits = digits * 10 + Int64(b) - 48
            count = count + 1
            cursor = cursor + 1
        }
        if (count == 0) {
            return (-1, pos)
        }
        for (_ in 0..(9 - count)) {
            digits = digits * 10
        }
        return (digits, cursor)
    }
    if (fixed) {
        return (-1, pos)
    }
    return (0, pos)
}

func layoutParseLayout(layout: String, value: String): ?LayoutDateTime {
    let layoutBytes = layout.toArray()
    let valueBytes = value.toArray()
    let dt = LayoutDateTime()
    var hour12 = false
    var ampm = ""
    var yday = 0
    var i = 0
    var pos = 0
    while (i < layoutBytes.size) {
        let (kind, length) = layoutTokenAt(layoutBytes, i)
        if (kind == "") {
            if (pos >= valueBytes.size || valueBytes[pos] != layoutBytes[i]) {
                return None
            }
            pos = pos + 1
            i = i + 1
            continue
        }
        i = i + length
        if (kind == "year4") {
            let (number, next) = layoutReadNumber(valueBytes, pos, 4, 4)
            if (number < 0) { return None }
            dt.year = number
            pos = next
        } else if (kind == "year2") {
            let (number, next) = layoutReadNumber(valueBytes, pos, 2, 2)
            if (number < 0) { return None }
            dt.year = if (number >= 69) { 1900 + number } else { 2000 + number }
            pos = next
        } else if (kind == "month2" || kind == "month") {
            let (number, next) = layoutReadNumber(valueBytes, pos, if (kind == "month2") { 2 } else { 1 }, 2)
            if (number <= 0) { return None }
            dt.month = number
            pos = next
        } else if (kind == "monthLong" || kind == "monthShort") {
            let names = if (kind == "monthLong") { MONTH_NAMES } else { MONTH_SHORT_NAMES }
            let (index, next) = layoutMatchNames(valueBytes, pos, names)
            if (index < 0) { return None }
            dt.month = index + 1
            pos = next
        } else if (kind == "weekdayLong" || kind == "weekdayShort") {
            let names = if (kind == "weekdayLong") { WEEKDAY_NAMES } else { WEEKDAY_SHORT_NAMES }
            let (index, next) = layoutMatchNames(valueBytes, pos, names)
            if (index < 0) { return None }
            pos = next
        } else if (kind == "day2" || kind == "day") {
            let (number, next) = layoutReadNumber(valueBytes, pos, if (kind == "day2") { 2 } else { 1 }, 2)
            if (number <= 0) { return None }
            dt.day = number
            pos = next
        } else if (kind == "daySpace") {
            var cursor = pos
            if (cursor < valueBytes.size && valueBytes[cursor] == b' ') {
                cursor = cursor + 1
            }
            let (number, next) = layoutReadNumber(valueBytes, cursor, 1, 2)
            if (number <= 0) { return None }
            dt.day = number
            pos = next
        } else if (kind == "hour24") {
            let (number, next) = layoutReadNumber(valueBytes, pos, 1, 2)
            if (number < 0) { return None }
            dt.hour = number
            pos = next
        } else if (kind == "hour12" || kind == "hour12n") {
            let (number, next) = layoutReadNumber(valueBytes, pos, if (kind == "hour12") { 2 } else { 1 }, 2)
            if (number <= 0 || number > 12) { return None }
            dt.hour = number
            hour12 = true
            pos = next
        } else if (kind == "minute2" || kind == "minute") {
            let (number, next) = layoutReadNumber(valueBytes, pos, if (kind == "minute2") { 2 } else { 1 }, 2)
            if (number < 0) { return None }
            dt.minute = number
            pos = next
        } else if (kind == "second2" || kind == "second") {
            let (number, next) = layoutReadNumber(valueBytes, pos, if (kind == "second2") { 2 } else { 1 }, 2)
            if (number < 0) { return None }
            dt.second = number
            pos = next
        } else if (kind == "yday3" || kind == "ydaySpace") {
            var cursor = pos
            if (kind == "ydaySpace") {
                while (cursor < valueBytes.size && valueBytes[cursor] == b' ') {
                    cursor = cursor + 1
                }
            }
            let (number, next) = layoutReadNumber(valueBytes, cursor, 1, 3)
            if (number <= 0) { return None }
            yday = number
            pos = next
        } else if (kind == "pmUpper") {
            if (layoutStartsWithAt(valueBytes, pos, "AM") || layoutStartsWithAt(valueBytes, pos, "PM")) {
                ampm = layoutSliceString(valueBytes, pos, pos + 2)
                pos = pos + 2
            } else {
                return None
            }
        } else if (kind == "pmLower") {
            if (layoutStartsWithAt(valueBytes, pos, "am") || layoutStartsWithAt(valueBytes, pos, "pm")) {
                ampm = layoutSliceString(valueBytes, pos, pos + 2)
                pos = pos + 2
            } else {
                return None
            }
        } else if (kind == "frac0" || kind == "frac9") {
            let (nano, next) = layoutParseFraction(valueBytes, pos, kind == "frac0")
            if (nano < 0) { return None }
            dt.nano = nano
            pos = next
        } else if (kind == "zoneName") {
            var cursor = pos
            while (cursor < valueBytes.size && layoutAsciiLetter(valueBytes[cursor])) {
                cursor = cursor + 1
            }
            if (cursor == pos) { return None }
            pos = cursor
        } else {
            let (offset, next) = layoutParseZone(valueBytes, pos, kind)
            if (next < 0) { return None }
            dt.offset = offset
            pos = next
        }
    }
    if (pos != valueBytes.size) {
        return None
    }
    if (yday > 0) {
        var remaining = yday
        var month: Int64 = 1
        while (month <= 12) {
            let days = daysInMonthOf(dt.year, month)
            if (remaining <= days) {
                break
            }
            remaining = remaining - days
            month = month + 1
        }
        if (month > 12) { return None }
        dt.month = month
        dt.day = remaining
    }
    if (dt.month < 1 || dt.month > 12 || dt.day < 1) {
        return None
    }
    if (dt.day > daysInMonthOf(dt.year, dt.month)) {
        return None
    }
    if (dt.hour > 23 || dt.minute > 59 || dt.second > 59) {
        return None
    }
    if (hour12) {
        let upperAmPm = asciiLower(ampm)
        if (upperAmPm == "pm") {
            if (dt.hour < 12) { dt.hour = dt.hour + 12 }
        } else if (upperAmPm == "am") {
            if (dt.hour == 12) { dt.hour = 0 }
        }
    }
    return Some(dt)
}

func layoutDateTimeToUtc(dt: LayoutDateTime): LayoutDateTime {
    if (dt.offset == 0) {
        return LayoutDateTime(year: dt.year, month: dt.month, day: dt.day, hour: dt.hour, minute: dt.minute, second: dt.second, nano: dt.nano)
    }
    let days = daysFromCivil(dt.year, dt.month, dt.day)
    let totalSeconds = days * 86400 + dt.hour * 3600 + dt.minute * 60 + dt.second - dt.offset
    let utcDays = layoutFloorDiv(totalSeconds, 86400)
    let daySeconds = totalSeconds - utcDays * 86400
    let (year, month, day) = civilFromDays(utcDays)
    return LayoutDateTime(year: year, month: month, day: day, hour: daySeconds / 3600, minute: (daySeconds % 3600) / 60, second: daySeconds % 60, nano: dt.nano)
}

func layoutFloorDiv(a: Int64, b: Int64): Int64 {
    if (a >= 0) {
        return a / b
    }
    return -((-a + b - 1) / b)
}

func layoutDateTimeUnixSeconds(dt: LayoutDateTime): Int64 {
    return daysFromCivil(dt.year, dt.month, dt.day) * 86400 + dt.hour * 3600 + dt.minute * 60 + dt.second
}

func layoutDateTimeUnixNano(dt: LayoutDateTime): Int64 {
    let utc = layoutDateTimeToUtc(dt)
    return layoutDateTimeUnixSeconds(utc) * 1000000000 + utc.nano
}

func layoutDateTimeFromUnix(seconds: Int64, nano: Int64): LayoutDateTime {
    let days = layoutFloorDiv(seconds, 86400)
    let daySeconds = seconds - days * 86400
    let (year, month, day) = civilFromDays(days)
    return LayoutDateTime(year: year, month: month, day: day, hour: daySeconds / 3600, minute: (daySeconds % 3600) / 60, second: daySeconds % 60, nano: nano)
}

func layoutDateTimeFromUnixNano(nano: Int64): LayoutDateTime {
    let seconds = layoutFloorDiv(nano, 1000000000)
    let rest = nano - seconds * 1000000000
    return layoutDateTimeFromUnix(seconds, rest)
}

func layoutInNanoWindow(year: Int64): Bool {
    return year >= 1678 && year <= 2261
}

func layoutClockOnSafeDay(dt: LayoutDateTime): LayoutDateTime {
    if (layoutInNanoWindow(dt.year)) {
        return dt
    }
    return LayoutDateTime(year: 2000, month: 1, day: 1, hour: dt.hour, minute: dt.minute, second: dt.second, nano: dt.nano)
}

func layoutDateTimeCompare(left: LayoutDateTime, right: LayoutDateTime): Int64 {
    let leftSeconds = layoutDateTimeUnixSeconds(left)
    let rightSeconds = layoutDateTimeUnixSeconds(right)
    if (leftSeconds < rightSeconds) {
        return -1
    }
    if (leftSeconds > rightSeconds) {
        return 1
    }
    if (left.nano < right.nano) {
        return -1
    }
    if (left.nano > right.nano) {
        return 1
    }
    return 0
}

func dateLookupGoLayout(format: String): String {
    if (format == "ANSIC") { return ANSIC_LAYOUT }
    if (format == "UnixDate") { return UNIX_DATE_LAYOUT }
    if (format == "RubyDate") { return RUBY_DATE_LAYOUT }
    if (format == "RFC822") { return RFC822_LAYOUT }
    if (format == "RFC822Z") { return RFC822Z_LAYOUT }
    if (format == "RFC850") { return RFC850_LAYOUT }
    if (format == "RFC1123") { return RFC1123_LAYOUT }
    if (format == "RFC1123Z") { return RFC1123Z_LAYOUT }
    if (format == "RFC3339") { return RFC3339_LAYOUT }
    if (format == "RFC3339Nano") { return RFC3339_NANO_LAYOUT }
    if (format == "") { return RFC3339_LAYOUT }
    return javaDateTimeFormatToGolangFormat(format)
}

func layoutRandomInt64(f: Faker, low: Int64, high: Int64): Int64 {
    var lo = low
    var hi = high
    if (lo > hi) {
        lo = high
        hi = low
    }
    return f.number(lo, hi)
}

func layoutRandomDateTimeBetween(f: Faker, start: LayoutDateTime, end: LayoutDateTime): LayoutDateTime {
    let startUtc = layoutDateTimeToUtc(start)
    let endUtc = layoutDateTimeToUtc(end)
    if (layoutInNanoWindow(startUtc.year) && layoutInNanoWindow(endUtc.year)) {
        let low = layoutDateTimeUnixSeconds(startUtc) * 1000000000 + startUtc.nano
        let high = layoutDateTimeUnixSeconds(endUtc) * 1000000000 + endUtc.nano
        return layoutDateTimeFromUnixNano(layoutRandomInt64(f, low, high))
    }
    var from = startUtc
    var to = endUtc
    if (layoutDateTimeCompare(from, to) > 0) {
        from = endUtc
        to = startUtc
    }
    let startSec = layoutDateTimeUnixSeconds(from)
    let endSec = layoutDateTimeUnixSeconds(to)
    let sec = layoutRandomInt64(f, startSec, endSec)
    var nano = 0
    if (startSec == endSec) {
        nano = layoutRandomInt64(f, from.nano, to.nano)
    } else if (sec == startSec) {
        nano = layoutRandomInt64(f, from.nano, 999999999)
    } else if (sec == endSec) {
        nano = layoutRandomInt64(f, 0, to.nano)
    } else {
        nano = layoutRandomInt64(f, 0, 999999999)
    }
    return layoutDateTimeFromUnix(sec, nano)
}
