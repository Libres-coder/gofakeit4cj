package gofakeit4cj

import std.collection.HashMap

// Map generator (upstream generate.go Map).

extend Faker {
    func mapWordValue(kind: String): String {
        if (kind == "bs") {
            return bS()
        }
        if (kind == "job") {
            return jobTitle()
        }
        if (kind == "name") {
            return name()
        }
        if (kind == "address") {
            return "${street()}, ${city()}, ${state()} ${zip()}"
        }
        return word()
    }

    func mapWordType(): String {
        let kind = randomString(["lorem", "bs", "job", "name", "address"])
        return mapWordValue(kind)
    }

    func mapWordSlice(): Array<String> {
        let count = number(3, 10)
        let values = Array<String>(count, repeat: "")
        for (i in 0..count) {
            values[i] = word()
        }
        return values
    }

    func mapNestedMap(kind: String): HashMap<String, Any> {
        let nested = HashMap<String, Any>()
        if (kind == "string") {
            let key = word()
            nested.add(key, mapWordType())
        } else if (kind == "int") {
            let key = word()
            nested.add(key, number(1, 10000000))
        } else if (kind == "float") {
            let key = word()
            nested.add(key, float32Range(Float32(1.0), Float32(1000000.0)))
        } else {
            let key = word()
            nested.add(key, mapWordSlice())
        }
        return nested
    }

    /// Upstream `Map`: generates a random map with 3 to 10 entries.
    /// Values are strings, Int64, Float32, string arrays or one-entry nested maps.
    public func map(): HashMap<String, Any> {
        let result = HashMap<String, Any>()
        let count = number(3, 10)
        for (_ in 0..count) {
            let kind = randomString(["string", "int", "float", "slice", "map"])
            if (kind == "string") {
                let key = word()
                result.add(key, mapWordType())
            } else if (kind == "int") {
                let key = word()
                result.add(key, number(1, 10000000))
            } else if (kind == "float") {
                let key = word()
                result.add(key, float32Range(Float32(1.0), Float32(1000000.0)))
            } else if (kind == "slice") {
                let key = word()
                result.add(key, mapWordSlice())
            } else {
                let nestedKind = randomString(["string", "int", "float", "slice"])
                let nested = mapNestedMap(nestedKind)
                let key = word()
                result.add(key, nested)
            }
        }
        return result
    }
}
