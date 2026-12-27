package gofakeit4cj

/// Options for [Faker.productISBN] (mirrors upstream `ISBNOptions`).
public class ISBNOptions {
    public let version: String
    public let separator: String

    /// Creates ISBN options; [version] is "10" or "13" and [separator] defaults to "-".
    public init(version!: String = "13", separator!: String = "-") {
        this.version = version
        this.separator = separator
    }
}
