package gofakeit4cj

extend Faker {
    /// Returns a random top-level domain suffix, e.g. "com".
    public func domainSuffix(): String {
        return DOMAIN_SUFFIXES[nextIndex(DOMAIN_SUFFIXES.size)]
    }

    /// Returns a random domain name, e.g. "wqkbnrt.dev".
    public func domainName(): String {
        return "${letterN(number(6, 12))}.${domainSuffix()}"
    }

    /// Returns a random user name, e.g. "smith_4821".
    public func username(): String {
        let sep = ["", ".", "_"][nextIndex(3)]
        return "${asciiLower(lastName())}${sep}${number(10, 9999)}"
    }

    /// Returns a random email address, e.g. "smith_4821@wqkbnrt.dev".
    public func email(): String {
        return "${username()}@${domainName()}"
    }

    /// Returns a random email address at a reserved example domain.
    public func safeEmail(): String {
        let suffix = ["com", "net", "org"][nextIndex(3)]
        return "${username()}@example.${suffix}"
    }

    /// Returns a random email address at a well-known free mail provider.
    public func freeEmail(): String {
        return "${username()}@${FREE_EMAIL_DOMAINS[nextIndex(FREE_EMAIL_DOMAINS.size)]}"
    }

    /// Returns a random HTTPS URL.
    public func url(): String {
        return "https://${domainName()}/${letterN(number(4, 10))}"
    }

    /// Returns a random IPv4 address.
    public func ipv4Address(): String {
        return "${number(1, 254)}.${number(0, 255)}.${number(0, 255)}.${number(1, 254)}"
    }

    /// Returns a random IPv6 address in fully expanded lower-case form.
    public func ipv6Address(): String {
        let sb = StringBuilder(39)
        for (i in 0..8) {
            if (i > 0) {
                sb.append(":")
            }
            sb.append(HEX_LOWER[nextIndex(16)])
            sb.append(HEX_LOWER[nextIndex(16)])
            sb.append(HEX_LOWER[nextIndex(16)])
            sb.append(HEX_LOWER[nextIndex(16)])
        }
        return sb.toString()
    }

    /// Returns a random MAC address, e.g. "A4:5E:60:1B:9C:02".
    public func macAddress(): String {
        let sb = StringBuilder(17)
        for (i in 0..6) {
            if (i > 0) {
                sb.append(":")
            }
            sb.append(HEX_UPPER[nextIndex(16)])
            sb.append(HEX_UPPER[nextIndex(16)])
        }
        return sb.toString()
    }

    /// Returns a random password of [length] characters (default 14).
    public func password(length!: Int64 = 14): String {
        if (length <= 0) {
            return ""
        }
        let sb = StringBuilder(length)
        for (_ in 0..length) {
            if (number(1, 10) <= 2) {
                sb.append(PASSWORD_SYMBOLS[nextIndex(PASSWORD_SYMBOLS.size)])
            } else {
                sb.append(ALNUM[nextIndex(ALNUM.size)])
            }
        }
        return sb.toString()
    }

    /// Returns a random browser User-Agent string.
    public func userAgent(): String {
        return USER_AGENTS[nextIndex(USER_AGENTS.size)]
    }

    /// Returns a random HTTP status code as a string.
    public func httpStatusCode(): String {
        return HTTP_STATUS_CODES[nextIndex(HTTP_STATUS_CODES.size)]
    }

    /// Returns a random HTTP method.
    public func httpMethod(): String {
        return HTTP_METHODS[nextIndex(HTTP_METHODS.size)]
    }

    /// Returns a placeholder image URL of the given size.
    public func imageUrl(width!: Int64 = 640, height!: Int64 = 480): String {
        return "https://picsum.photos/seed/${randomString(8)}/${width}/${height}"
    }
}
