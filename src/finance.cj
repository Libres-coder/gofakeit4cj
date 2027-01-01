package gofakeit4cj

import std.convert.Parsable
import std.time.DateTime

extend Faker {
    /// Returns a random ISO 4217 currency code, e.g. "CNY".
    public func currencyShort(): String {
        return CURRENCY_CODES[nextIndex(CURRENCY_CODES.size)]
    }

    /// Returns a random currency name, e.g. "Chinese Yuan".
    public func currencyLong(): String {
        return CURRENCY_NAMES[nextIndex(CURRENCY_NAMES.size)]
    }

    /// Returns a random credit card brand display name, e.g. "American Express".
    public func creditCardType(): String {
        let typeName = randomString(D_CREDIT_CARD_TYPES)
        return creditCardSpecTable()[typeName].display
    }

    /// Returns a random Luhn-valid credit card number.
    ///
    /// Equivalent to [creditCardNumber(options:)] with default options: all card
    /// networks from `D_CREDIT_CARD_TYPES`, no fixed bin and no gaps.
    public func creditCardNumber(): String {
        return creditCardNumber(CreditCardOptions())
    }

    /// Returns a random Luhn-valid credit card number using [options].
    ///
    /// With no types selected all networks from `D_CREDIT_CARD_TYPES` are used.
    /// Each entry in [CreditCardOptions.types] can be a network key such as
    /// "american-express" or a display name such as "American Express".
    /// [CreditCardOptions.bins] overrides the generated prefix and
    /// [CreditCardOptions.gaps] inserts spaces at the network's group boundaries.
    public func creditCardNumber(options: CreditCardOptions): String {
        var types = options.types
        if (types.size == 0) {
            types = D_CREDIT_CARD_TYPES
        }
        let table = creditCardSpecTable()
        var ccType = randomString(types)
        let cardInfo = match (creditCardSpecByType(ccType)) {
            case Some(spec) => spec
            case None =>
                ccType = randomString(D_CREDIT_CARD_TYPES)
                table[ccType]
        }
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
        return digitN(3)
    }

    /// Returns a random credit card expiry date as "MM/YY", one to ten years from the current year.
    public func creditCardExp(): String {
        let currentYear = DateTime.now().year - 2000
        return "${pad2(number(1, 12))}/${(currentYear + number(1, 10)).toString()}"
    }

    /// Returns a random 13-digit EAN-style barcode string.
    public func barcode(): String {
        return numerify("#############")
    }
}
