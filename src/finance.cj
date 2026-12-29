package gofakeit4cj

import std.convert.Parsable

extend Faker {
    /// Returns a random ISO 4217 currency code, e.g. "CNY".
    public func currencyShort(): String {
        return CURRENCY_CODES[nextIndex(CURRENCY_CODES.size)]
    }

    /// Returns a random currency name, e.g. "Chinese Yuan".
    public func currencyLong(): String {
        return CURRENCY_NAMES[nextIndex(CURRENCY_NAMES.size)]
    }

    /// Returns a random credit card brand.
    public func creditCardType(): String {
        return CREDIT_CARD_TYPES[nextIndex(CREDIT_CARD_TYPES.size)]
    }

    /// Returns a random Luhn-valid 16-digit credit card number (for testing only).
    public func creditCardNumber(): String {
        let digits = Array<Int64>(16, repeat: 0)
        var sum = 0
        for (i in 0..15) {
            let d = number(0, 9)
            digits[i] = d
            var v = d
            if (i % 2 == 0) {
                v = v * 2
                if (v > 9) {
                    v = v - 9
                }
            }
            sum = sum + v
        }
        digits[15] = (10 - (sum % 10)) % 10
        let sb = StringBuilder(16)
        for (i in 0..16) {
            sb.append(digits[i].toString())
        }
        return sb.toString()
    }

    /// Returns a random Luhn-valid credit card number using [options].
    ///
    /// With no types selected all networks from `D_CREDIT_CARD_TYPES` are used.
    /// [CreditCardOptions.bins] overrides the generated prefix and
    /// [CreditCardOptions.gaps] inserts spaces at the network's group boundaries.
    public func creditCardNumber(options: CreditCardOptions): String {
        var types = options.types
        if (types.size == 0) {
            types = D_CREDIT_CARD_TYPES
        }
        let table = creditCardSpecTable()
        var ccType = randomString(types)
        if (!table.contains(ccType)) {
            ccType = randomString(D_CREDIT_CARD_TYPES)
        }
        let cardInfo = table[ccType]
        let length = Int64(randomUint(cardInfo.lengths))
        var digits = ""
        if (options.bins.size >= 1) {
            digits = randomString(options.bins)
        } else {
            digits = randomUint(cardInfo.patterns).toString()
        }
        let prefixLen = digits.size
        let diff = length - digits.size
        if (diff > 0) {
            let sb = StringBuilder(length)
            sb.append(digits)
            for (_ in 0..diff) {
                sb.append("#")
            }
            digits = sb.toString()
        } else if (diff < 0) {
            digits = digits[0..length]
        }
        digits = numerify(digits)
        let targetLen = digits.size
        let first = UInt64.parse(digits)
        var value = first
        while (!creditCardLuhnValid(creditCardFormatValue(value, targetLen))) {
            value = value + 1u64
        }
        if (diff > 0 && !creditCardFormatValue(value, targetLen).startsWith(digits[0..prefixLen])) {
            value = first
            while (!creditCardLuhnValid(creditCardFormatValue(value, targetLen))) {
                value = value - 1u64
            }
        }
        var numStr = creditCardFormatValue(value, targetLen)
        if (options.gaps) {
            for (i in 0..cardInfo.gaps.size) {
                let spotIdx = Int64(cardInfo.gaps[i]) + i
                if (spotIdx < numStr.size) {
                    numStr = numStr[0..spotIdx] + " " + numStr[spotIdx..numStr.size]
                }
            }
        }
        return numStr
    }

    /// Returns a random 3-digit credit card CVV.
    public func creditCardCvv(): String {
        return numerify("###")
    }

    /// Returns a random credit card expiry date as "MM/YY" (years 2026 - 2035).
    public func creditCardExp(): String {
        return "${pad2(number(1, 12))}/${pad2(number(26, 35))}"
    }

    /// Returns a random 13-digit EAN-style barcode string.
    public func barcode(): String {
        return numerify("#############")
    }
}
