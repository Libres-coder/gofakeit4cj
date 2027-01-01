package gofakeit4cj

/// Options for [Faker.creditCardNumber].
///
/// Mirrors upstream `CreditCardOptions`: [types] restricts the card networks
/// (empty means all networks) and accepts either keys such as "american-express"
/// or display names from [Faker.creditCardType] such as "American Express";
/// [bins] supplies optional prefixes picked before generating the rest of the
/// digits, and [gaps] inserts spaces at the card network's group boundaries.
public class CreditCardOptions {
    public let types: Array<String>
    public let bins: Array<String>
    public let gaps: Bool

    public init(types!: Array<String> = Array<String>(), bins!: Array<String> = Array<String>(), gaps!: Bool = false) {
        this.types = types
        this.bins = bins
        this.gaps = gaps
    }
}
