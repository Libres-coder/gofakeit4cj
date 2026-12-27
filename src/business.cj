package gofakeit4cj

// Business-related data tables. Adapted from brianvoe/gofakeit (MIT License).

let COMPANY_SUFFIXES: Array<String> = [
    "Inc", "LLC", "Ltd", "Group", "Corp", "Co", "PLC", "GmbH", "Holdings", "Partners"
]

let PRODUCT_ADJECTIVES: Array<String> = [
    "Small", "Ergonomic", "Rustic", "Intelligent", "Gorgeous", "Incredible", "Fantastic",
    "Practical", "Sleek", "Awesome", "Generic", "Handcrafted", "Handmade", "Licensed",
    "Refined", "Unbranded", "Tasty", "Generic", "Fantastic", "Recycled"
]

let PRODUCT_NOUNS: Array<String> = [
    "Chair", "Car", "Computer", "Keyboard", "Mouse", "Bike", "Ball", "Gloves", "Pants", "Shirt",
    "Table", "Shoes", "Hat", "Plate", "Knife", "Bottle", "Coat", "Lamp", "Clock", "Watch"
]

let PRODUCT_CATEGORIES: Array<String> = [
    "Electronics", "Home & Garden", "Clothing", "Sports", "Books", "Toys", "Health", "Beauty",
    "Automotive", "Tools", "Office", "Food", "Music", "Games", "Outdoors", "Pet Supplies"
]

extend Faker {
    /// Returns a random company suffix, e.g. "LLC".
    public func companySuffix(): String {
        return COMPANY_SUFFIXES[nextIndex(COMPANY_SUFFIXES.size)]
    }

    /// Returns a random company name, e.g. "Smith Group".
    public func company(): String {
        return "${lastName()} ${companySuffix()}"
    }

    /// Returns a random product adjective.
    public func productAdjective(): String {
        return PRODUCT_ADJECTIVES[nextIndex(PRODUCT_ADJECTIVES.size)]
    }

    /// Returns a random product noun.
    public func productNoun(): String {
        return PRODUCT_NOUNS[nextIndex(PRODUCT_NOUNS.size)]
    }

    /// Returns a random product name, e.g. "Sleek Keyboard".
    public func productName(): String {
        return "${productAdjective()} ${productNoun()}"
    }

    /// Returns a random product category.
    public func productCategory(): String {
        return PRODUCT_CATEGORIES[nextIndex(PRODUCT_CATEGORIES.size)]
    }

    /// Returns a random product price in [1.0, 1500.0).
    public func productPrice(): Float64 {
        return float64Range(1.0, 1500.0)
    }
}
