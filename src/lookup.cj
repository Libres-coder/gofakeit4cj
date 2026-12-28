package gofakeit4cj

import std.collection.ArrayList
import std.collection.HashMap
import std.sort.sort

// Upstream lookup.go: function lookup registry and its metadata types.
// Upstream: brianvoe/gofakeit (MIT License; see NOTICE).

/// Describes one parameter of a lookup generator (mirrors upstream `Param`).
public class Param {
    public let field: String
    public let display: String
    public let paramType: String
    public let optional: Bool
    public let defaultValue: String
    public let options: Array<String>
    public let description: String

    /// [paramType] mirrors upstream `Param.Type` (renamed because `type` is a Cangjie keyword).
    public init(field!: String = "", display!: String = "", paramType!: String = "", optional!: Bool = false, defaultValue!: String = "", options!: Array<String> = Array<String>(), description!: String = "") {
        this.field = field
        this.display = display
        this.paramType = paramType
        this.optional = optional
        this.defaultValue = defaultValue
        this.options = options
        this.description = description
    }
}

/// Parameter values passed to a lookup generator (mirrors upstream `MapParams`).
public class MapParams {
    private let values = HashMap<String, ArrayList<String>>()

    public init() {}

    /// Upstream `MapParams.Add`: appends [value] to the list of [field].
    public func add(field: String, value: String): Unit {
        match (values.get(field)) {
            case Some(list) => list.add(value)
            case None =>
                let list = ArrayList<String>()
                list.add(value)
                values.add(field, list)
        }
    }

    /// Upstream `MapParams.Get`: values registered for [field], or an empty array when absent.
    public func get(field: String): Array<String> {
        return match (values.get(field)) {
            case Some(list) => list.toArray()
            case None => Array<String>()
        }
    }

    /// Upstream `MapParams.Size`: number of distinct fields.
    public func size(): Int64 {
        return values.size
    }

    func hasField(field: String): Bool {
        return values.contains(field)
    }
}

/// Generate callback of a lookup entry (mirrors upstream `Info.Generate`).
/// Upstream reports failures through `error`; Cangjie callbacks throw exceptions instead.
public type GenerateFunc = (Faker, ?MapParams, Info) -> Any

/// Metadata and generator of a lookup function (mirrors upstream `Info`).
public class Info {
    public var display: String
    public var category: String
    public var description: String
    public var example: String
    public var output: String
    public var aliases: Array<String>
    public var keywords: Array<String>
    public var contentType: String
    public var params: Array<Param>
    public var generate: ?GenerateFunc

    public init(display!: String = "", category!: String = "", description!: String = "", example!: String = "", output!: String = "", aliases!: Array<String> = Array<String>(), keywords!: Array<String> = Array<String>(), contentType!: String = "", params!: Array<Param> = Array<Param>(), generate!: ?GenerateFunc = None) {
        this.display = display
        this.category = category
        this.description = description
        this.example = example
        this.output = output
        this.aliases = aliases
        this.keywords = keywords
        this.contentType = contentType
        this.params = params
        this.generate = generate
    }
}

/// Column/field description used by the CSV/JSON/XML/SQL/FixedWidth generators (mirrors upstream `Field`).
public class Field {
    public var name: String
    public var function: String
    public var params: MapParams

    public init(name!: String = "", function!: String = "", params!: ?MapParams = None) {
        this.name = name
        this.function = function
        this.params = match (params) {
            case Some(value) => value
            case None => MapParams()
        }
    }
}

// Global registry behind AddFuncLookup/GetFuncLookup/RemoveFuncLookup/GetRandomSimpleFunc.
var funcLookups = HashMap<String, Info>()
var builtinLookupsReady = false

// Built-in metadata is registered lazily on first use, mirroring upstream's init().
func ensureLookupReady(): Unit {
    if (!builtinLookupsReady) {
        builtinLookupsReady = true
        registerBuiltinLookups()
    }
}

func internalFieldsInfo(): Info {
    return Info(
        description: "Example fields for generating csv, json, xml, etc",
        output: "gofakeit.Field",
        generate: Some({f, _m, _info =>
            let functionName = getRandomSimpleFunc(f)[0]
            return Field(name: functionName, function: functionName)
        })
    )
}

/// Returns the entry stored under [key] in [infos].
/// @throws IllegalStateException when [key] is not present in [infos]
func requireRegisteredInfo(infos: HashMap<String, Info>, key: String): Info {
    match (infos.get(key)) {
        case Some(info) => return info
        case None => throw IllegalStateException("lookup entry not found: ${key}")
    }
}

/// Upstream `NewMapParams`: creates an empty parameter map.
public func newMapParams(): MapParams {
    return MapParams()
}

/// Upstream `AddFuncLookup`: registers [info] under [functionName], defaulting contentType to "text/plain".
public func addFuncLookup(functionName: String, info: Info): Unit {
    ensureLookupReady()
    if (info.contentType == "") {
        info.contentType = "text/plain"
    }
    funcLookups.add(functionName, info)
}

/// Upstream `GetFuncLookup`: returns the registered entry, or None when unknown.
/// The internal "fields" entry takes precedence, like upstream.
public func getFuncLookup(functionName: String): ?Info {
    ensureLookupReady()
    if (functionName == "fields") {
        return Some(internalFieldsInfo())
    }
    return funcLookups.get(functionName)
}

/// Upstream `RemoveFuncLookup`: removes [functionName] from the registry when present.
public func removeFuncLookup(functionName: String): Unit {
    ensureLookupReady()
    funcLookups.remove(functionName)
}

/// Picks a random parameterless entry from [infos], sorting keys first so the same seed is stable.
///
/// @throws IllegalStateException when [infos] contains no parameterless entry
func pickRandomSimpleLookup(infos: HashMap<String, Info>, f: Faker): (String, Info) {
    let keys = ArrayList<String>()
    let simple = HashMap<String, Info>()
    for (pair in infos) {
        if (pair[1].params.size == 0) {
            keys.add(pair[0])
            simple.add(pair[0], pair[1])
        }
    }
    if (keys.size == 0) {
        throw IllegalStateException("no simple lookup functions registered")
    }
    sort(keys)
    let pickedKey = keys[f.nextIndex(keys.size)]
    return (pickedKey, requireRegisteredInfo(simple, pickedKey))
}

/// Upstream `GetRandomSimpleFunc`: picks a random registered entry without parameters.
/// Keys are sorted first so the same seed selects the same entry.
///
/// @throws IllegalStateException when no simple entry is registered
public func getRandomSimpleFunc(f: Faker): (String, Info) {
    ensureLookupReady()
    return pickRandomSimpleLookup(funcLookups, f)
}
