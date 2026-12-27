package gofakeit4cj

extend Faker {
    /// Returns a random city name.
    public func city(): String {
        return CITIES[nextIndex(CITIES.size)]
    }

    /// Returns a random US state name.
    public func state(): String {
        return STATES[nextIndex(STATES.size)]
    }

    /// Returns a random US state abbreviation (independent draw from [state]).
    public func stateAbbrev(): String {
        return STATE_ABBRS[nextIndex(STATE_ABBRS.size)]
    }

    /// Returns a random street prefix, e.g. "North".
    public func streetPrefix(): String {
        return STREET_PREFIXES[nextIndex(STREET_PREFIXES.size)]
    }

    /// Returns a random street suffix, e.g. "Avenue".
    public func streetSuffix(): String {
        return STREET_SUFFIXES[nextIndex(STREET_SUFFIXES.size)]
    }

    /// Returns a random street name without number or suffix.
    public func streetName(): String {
        return STREET_NAMES[nextIndex(STREET_NAMES.size)]
    }

    /// Returns a random house number as a decimal string (1 - 9999).
    public func streetNumber(): String {
        return number(1, 9999).toString()
    }

    /// Returns a random street address, e.g. "4821 Maple Avenue".
    public func street(): String {
        return "${streetNumber()} ${streetName()} ${streetSuffix()}"
    }

    /// Returns a random 5-digit US ZIP code.
    public func zip(): String {
        return numerify("#####")
    }

    /// Returns a random country name.
    public func country(): String {
        return COUNTRIES[nextIndex(COUNTRIES.size)]
    }

    /// Returns a random ISO 3166-1 alpha-2 country code (independent draw from [country]).
    public func countryCode(): String {
        return COUNTRY_CODES[nextIndex(COUNTRY_CODES.size)]
    }

    /// Returns a random full address, e.g. "4821 Maple Avenue, Austin, TX 78701".
    public func address(): String {
        return "${street()}, ${city()}, ${stateAbbrev()} ${zip()}"
    }

    /// Returns a random latitude in [-90, 90).
    public func latitude(): Float64 {
        return float64Range(-90.0, 90.0)
    }

    /// Returns a random longitude in [-180, 180).
    public func longitude(): Float64 {
        return float64Range(-180.0, 180.0)
    }

    /// Returns a random IANA time zone name, e.g. "Asia/Shanghai".
    public func timezone(): String {
        return TIMEZONES[nextIndex(TIMEZONES.size)]
    }
}
