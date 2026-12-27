package gofakeit4cj

extend Faker {
    /// Returns a random colour name, e.g. "teal".
    public func color(): String {
        return COLOR_NAMES[nextIndex(COLOR_NAMES.size)]
    }

    /// Returns a random colour name that is safe for simple UI palettes.
    public func safeColor(): String {
        return SAFE_COLORS[nextIndex(SAFE_COLORS.size)]
    }

    /// Returns a random hex colour, e.g. "#3fa9c2".
    public func hexColor(): String {
        let sb = StringBuilder(7)
        sb.append("#")
        for (_ in 0..6) {
            sb.append(HEX_LOWER[nextIndex(16)])
        }
        return sb.toString()
    }

    /// Returns a random RGB triplet as [r, g, b], each component in [0, 255].
    public func rgbColor(): Array<Int64> {
        return [number(0, 255), number(0, 255), number(0, 255)]
    }

    /// Returns a random CSS rgb() colour string, e.g. "rgb(63, 169, 194)".
    public func rgbColorString(): String {
        return "rgb(${number(0, 255)}, ${number(0, 255)}, ${number(0, 255)})"
    }
}
