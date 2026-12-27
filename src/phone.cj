package gofakeit4cj

extend Faker {
    /// Returns a random 3-digit US area code (200 - 999).
    public func areaCode(): String {
        return number(200, 999).toString()
    }

    /// Returns a random 3-digit US exchange code (200 - 999).
    public func exchangeCode(): String {
        return number(200, 999).toString()
    }

    /// Returns a random 4-digit line number ("0000" - "9999").
    public func lineNumber(): String {
        return numerify("####")
    }

    /// Returns a random US phone number, e.g. "415-555-2671".
    public func phone(): String {
        return numerify("###-###-####")
    }

    /// Returns a formatted US phone number, e.g. "(415) 555-2671".
    public func phoneFormatted(): String {
        return "(${areaCode()}) ${number(200, 999)}-${lineNumber()}"
    }

    /// Returns a random toll-free phone number, e.g. "800-555-0199".
    public func tollFreePhone(): String {
        return numerify("8##-###-####")
    }

    /// Returns a random E.164 phone number, e.g. "+14155552671".
    public func e164Phone(): String {
        return "+1${number(2, 9)}${numerify("#########")}"
    }
}
