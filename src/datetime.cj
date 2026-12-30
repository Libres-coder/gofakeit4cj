package gofakeit4cj

import std.convert.Parsable

let MONTH_NAMES: Array<String> = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
]

let WEEKDAY_NAMES: Array<String> = [
    "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
]

// Day number of 1970-01-01 is 0 (Unix epoch); the default date range is 1970 - 2037.
let DATE_MIN_DAY: Int64 = 0
let DATE_MAX_DAY: Int64 = 24836

func pad2(value: Int64): String {
    if (value < 0) {
        return value.toString()
    }
    if (value < 10) {
        return "0${value.toString()}"
    }
    return value.toString()
}

func pad4(value: Int64): String {
    let s = value.toString()
    if (s.size >= 4) {
        return s
    }
    let sb = StringBuilder(4)
    for (_ in 0..(4 - s.size)) {
        sb.append("0")
    }
    sb.append(s)
    return sb.toString()
}

func isLeapYear(year: Int64): Bool {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)
}

func daysInMonthOf(year: Int64, month: Int64): Int64 {
    if (month == 2) {
        if (isLeapYear(year)) {
            return 29
        }
        return 28
    }
    if (month == 4 || month == 6 || month == 9 || month == 11) {
        return 30
    }
    return 31
}

/// Days since 1970-01-01 for a proleptic Gregorian date (Howard Hinnant's algorithm).
func daysFromCivil(year: Int64, month: Int64, day: Int64): Int64 {
    var y = year
    if (month <= 2) {
        y = y - 1
    }
    var era: Int64 = 0
    if (y >= 0) {
        era = y / 400
    } else {
        era = (y - 399) / 400
    }
    let yoe = y - era * 400
    var mp = month - 3
    if (month <= 2) {
        mp = month + 9
    }
    let doy = (153 * mp + 2) / 5 + day - 1
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
    return era * 146097 + doe - 719468
}

/// Converts days since 1970-01-01 to (year, month, day).
func civilFromDays(dayNumber: Int64): (Int64, Int64, Int64) {
    let z = dayNumber + 719468
    var era: Int64 = 0
    if (z >= 0) {
        era = z / 146097
    } else {
        era = (z - 146096) / 146097
    }
    let doe = z - era * 146097
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
    let y = yoe + era * 400
    let dayOffsetBeforeYear = 365 * yoe + yoe / 4 - yoe / 100
    let doy = doe - dayOffsetBeforeYear
    let mp = (5 * doy + 2) / 153
    let d = doy - (153 * mp + 2) / 5 + 1
    var m = mp - 9
    if (mp < 10) {
        m = mp + 3
    }
    var year = y
    if (m <= 2) {
        year = y + 1
    }
    return (year, m, d)
}

/// Parses a "YYYY-MM-DD" string into days since 1970-01-01.
/// @throws IllegalArgumentException when the format or the calendar date is invalid.
func parseDateToDays(value: String): Int64 {
    let parts = value.split("-")
    if (parts.size != 3) {
        throw IllegalArgumentException("date must be formatted as YYYY-MM-DD, got: ${value}")
    }
    let y = Int64.parse(parts[0])
    let m = Int64.parse(parts[1])
    let d = Int64.parse(parts[2])
    if (m < 1 || m > 12 || d < 1) {
        throw IllegalArgumentException("invalid calendar date: ${value}")
    }
    if (d > daysInMonthOf(y, m)) {
        throw IllegalArgumentException("invalid calendar date: ${value}")
    }
    return daysFromCivil(y, m, d)
}

func formatDays(dayNumber: Int64): String {
    let (year, month, day) = civilFromDays(dayNumber)
    return "${pad4(year)}-${pad2(month)}-${pad2(day)}"
}

extend Faker {
    /// Returns a random date between 1970-01-01 and 2037-12-31 as "YYYY-MM-DD".
    public func date(): String {
        return formatDays(number(DATE_MIN_DAY, DATE_MAX_DAY))
    }

    /// Returns a random date between [start] and [end] (both inclusive, "YYYY-MM-DD").
    ///
    /// @throws IllegalArgumentException when start or end is not a valid "YYYY-MM-DD" date
    public func dateRange(start: String, end: String): String {
        let fromDay = parseDateToDays(start)
        let toDay = parseDateToDays(end)
        if (fromDay > toDay) {
            return formatDays(number(toDay, fromDay))
        }
        return formatDays(number(fromDay, toDay))
    }

    /// Returns a random date-time string, e.g. "2024-03-18 14:05:59".
    public func dateTime(): String {
        return "${date()} ${timeString()}"
    }

    /// Returns a random timestamp string, e.g. "14:05:59".
    public func timeString(): String {
        return "${pad2(number(0, 23))}:${pad2(number(0, 59))}:${pad2(number(0, 59))}"
    }

    /// Returns a random year between 1970 and 2037.
    public func year(): Int64 {
        return number(1970, 2037)
    }

    /// Returns a random month number (1 - 12).
    public func month(): Int64 {
        return number(1, 12)
    }

    /// Returns a random month name, e.g. "March".
    public func monthString(): String {
        return MONTH_NAMES[nextIndex(MONTH_NAMES.size)]
    }

    /// Returns a random day of month (1 - 28).
    public func day(): Int64 {
        return number(1, 28)
    }

    /// Returns a random weekday name, e.g. "Friday".
    public func weekday(): String {
        return WEEKDAY_NAMES[nextIndex(WEEKDAY_NAMES.size)]
    }

    /// Returns a random hour (0 - 23).
    public func hour(): Int64 {
        return number(0, 23)
    }

    /// Returns a random minute (0 - 59).
    public func minute(): Int64 {
        return number(0, 59)
    }

    /// Returns a random second (0 - 59).
    public func second(): Int64 {
        return number(0, 59)
    }

    /// Returns a random Unix timestamp (seconds) between 1970 and 2033.
    public func unixTime(): Int64 {
        return number(0, 2000000000)
    }

    /// Returns a random nanosecond value (0 - 999999999).
    public func nanosecond(): Int64 {
        return number(0, 999999999)
    }
}
