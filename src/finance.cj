package gofakeit4cj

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
