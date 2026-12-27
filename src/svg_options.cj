package gofakeit4cj

/// Options for [Faker.svg] (mirrors upstream `SVGOptions`).
/// Zero values (0 / "" / empty array) are replaced with random defaults.
public class SVGOptions {
    public let width: Int64
    public let height: Int64
    public let svgType: String
    public let colors: Array<String>

    /// Creates SVG options; [svgType] mirrors upstream `SVGOptions.Type` (renamed because `type` is a Cangjie keyword).
    public init(width!: Int64 = 0, height!: Int64 = 0, svgType!: String = "", colors!: Array<String> = Array<String>()) {
        this.width = width
        this.height = height
        this.svgType = svgType
        this.colors = colors
    }
}
