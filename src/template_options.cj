package gofakeit4cj

import std.collection.HashMap

/// Signature of a custom function passed to [Faker.template] through
/// [TemplateOptions.funcs]. Arguments are evaluated template operands; the
/// return value is written back with the usual template formatting rules.
public type TemplateFunc = (Array<Any>) -> Any

/// Options for [Faker.template] (mirrors upstream `TemplateOptions`).
public class TemplateOptions {
    public let funcs: HashMap<String, TemplateFunc>
    public let data: Any

    public init(funcs!: HashMap<String, TemplateFunc> = HashMap<String, TemplateFunc>(), data!: Any = ()) {
        this.funcs = funcs
        this.data = data
    }
}

/// Options for [Faker.markdown] (mirrors upstream `MarkdownOptions`, which has no fields).
public class MarkdownOptions {
    public init() {}
}

/// Options for [Faker.emailText] (mirrors upstream `EmailOptions`, which has no fields).
public class EmailOptions {
    public init() {}
}
