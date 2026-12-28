package gofakeit4cj

// Options for the CSV/JSON/XML/SQL/FixedWidth generators (mirror upstream
// CSVOptions, JSONOptions, XMLOptions, SQLOptions and FixedWidthOptions).

/// Options for [Faker.csv]. Empty delimiter falls back to ","; rowCount must be > 0.
public class CSVOptions {
    public let delimiter: String
    public let rowCount: Int64
    public let fields: Array<Field>

    public init(delimiter!: String = "", rowCount!: Int64 = 0, fields!: Array<Field> = Array<Field>()) {
        this.delimiter = delimiter
        this.rowCount = rowCount
        this.fields = fields
    }
}

/// Options for [Faker.json]. [jsonType] mirrors upstream `JSONOptions.Type` ("array" or "object").
public class JSONOptions {
    public let jsonType: String
    public let rowCount: Int64
    public let indent: Bool
    public let fields: Array<Field>

    public init(jsonType!: String = "", rowCount!: Int64 = 0, indent!: Bool = false, fields!: Array<Field> = Array<Field>()) {
        this.jsonType = jsonType
        this.rowCount = rowCount
        this.indent = indent
        this.fields = fields
    }
}

/// Options for [Faker.xml]. [xmlType] mirrors upstream `XMLOptions.Type` ("single" or "array").
public class XMLOptions {
    public let xmlType: String
    public let rootElement: String
    public let recordElement: String
    public let rowCount: Int64
    public let indent: Bool
    public let fields: Array<Field>

    public init(xmlType!: String = "", rootElement!: String = "", recordElement!: String = "", rowCount!: Int64 = 0, indent!: Bool = false, fields!: Array<Field> = Array<Field>()) {
        this.xmlType = xmlType
        this.rootElement = rootElement
        this.recordElement = recordElement
        this.rowCount = rowCount
        this.indent = indent
        this.fields = fields
    }
}

/// Options for [Faker.sql].
public class SQLOptions {
    public let table: String
    public let count: Int64
    public let fields: Array<Field>

    public init(table!: String = "", count!: Int64 = 0, fields!: Array<Field> = Array<Field>()) {
        this.table = table
        this.count = count
        this.fields = fields
    }
}

/// Options for [Faker.fixedWidth].
public class FixedWidthOptions {
    public let rowCount: Int64
    public let fields: Array<Field>

    public init(rowCount!: Int64 = 0, fields!: Array<Field> = Array<Field>()) {
        this.rowCount = rowCount
        this.fields = fields
    }
}
