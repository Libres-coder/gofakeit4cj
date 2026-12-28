package gofakeit4cj

import std.random.Random

/**
 * Faker is the core entry point of gofakeit4cj.
 *
 * A Faker owns an isolated random source, so every instance is independent
 * and safe to use from a single thread. Pass a seed to obtain a deterministic
 * stream of fake data (useful for reproducible tests), or use the no-argument
 * constructor for a non-deterministic stream.
 *
 * Example:
 * {{{
 * let f = Faker(42)
 * println(f.name())
 * println(f.email())
 * }}}
 */
public class Faker {
    let rng: Random
    private let initialSeed: UInt64

    /// Maximum nesting depth used by [structFill] and [sliceFill] (mirrors upstream `RecursiveDepth`, default 10).
    public var recursiveDepth: Int64 = 10

    /// Creates a Faker with a non-deterministic (system seeded) random source.
    public init() {
        rng = Random()
        initialSeed = 0
    }

    /// Creates a Faker with a deterministic random source for the given seed.
    public init(seed: UInt64) {
        rng = Random(seed)
        initialSeed = seed
    }

    /// Returns the seed that was passed to [init(seed)] (0 for the default constructor).
    public func seedValue(): UInt64 {
        return initialSeed
    }

    // ------------------------------------------------------------------
    // Primitive random helpers
    // ------------------------------------------------------------------

    /// Returns a random boolean.
    public func bool(): Bool {
        return rng.nextBool()
    }

    /// Returns a random Int64 over the full Int64 range.
    public func int64(): Int64 {
        return rng.nextInt64()
    }

    /// Returns a random UInt64 over the full UInt64 range.
    public func uint64(): UInt64 {
        return rng.nextUInt64()
    }

    /// Returns a random Int64 in [0, max). Returns 0 when max <= 0.
    public func int64Below(max: Int64): Int64 {
        if (max <= 0) {
            return 0
        }
        return rng.nextInt64(max)
    }

    /// Returns a random Int64 in [min, max] (both inclusive).
    ///
    /// The whole Int64 range is supported: small ranges use a single bounded
    /// draw, while ranges spanning more than half of the Int64 space use
    /// rejection sampling so that no overflow can occur.
    ///
    /// @throws IllegalArgumentException when min > max
    public func number(min: Int64, max: Int64): Int64 {
        if (min > max) {
            throw IllegalArgumentException("min (${min}) must be <= max (${max})")
        }
        if (min == max) {
            return min
        }
        // Fast path: distance = max - min fits in Int64 without overflow, and
        // distance + 1 is a valid positive bound for nextInt64(bound).
        if (min >= 0 || max <= Int64.Max + min) {
            let distance = max - min
            if (distance < Int64.Max) {
                return rng.nextInt64(distance + 1) + min
            }
        }
        // Huge range: rejection sampling. The range covers at least half of the
        // Int64 space, so the loop accepts with probability >= 1/2 per draw.
        var candidate = rng.nextInt64()
        while (candidate < min || candidate > max) {
            candidate = rng.nextInt64()
        }
        return candidate
    }

    /// Returns a random Int64 in [min, max] with an empty range tolerated (returns min).
    public func numberOrMin(min: Int64, max: Int64): Int64 {
        if (min >= max) {
            return min
        }
        return number(min, max)
    }

    /// Returns a random Float64 in [0, 1).
    public func float64(): Float64 {
        return rng.nextFloat64()
    }

    /// Returns a random Float64 in [min, max).
    ///
    /// @throws IllegalArgumentException when min > max
    public func float64Range(min: Float64, max: Float64): Float64 {
        if (min > max) {
            throw IllegalArgumentException("min (${min}) must be <= max (${max})")
        }
        if (!(min < max)) {
            return min
        }
        return min + rng.nextFloat64() * (max - min)
    }

    /// Returns a random Float64 in [0, max).
    public func float64Below(max: Float64): Float64 {
        if (max <= 0.0) {
            return 0.0
        }
        return rng.nextFloat64() * max
    }

    /// Internal helper shared by the extension files in this package.
    func nextIndex(size: Int64): Int64 {
        if (size <= 1) {
            return 0
        }
        return rng.nextInt64(size)
    }
}
