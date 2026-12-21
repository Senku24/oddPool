/// An exact distance in integer ticks (app.md §05). Signed, so it can also hold a difference.
///
/// Never build one from a `Double` or from formatted text: parse input with
/// `NumberInputParser`, display with `DistanceFormatter`.
public struct Distance: Hashable, Comparable, Codable, Sendable {
    /// The distance in ticks (1 m = 300,000; 1 yd = 274,320).
    public let ticks: Int64

    /// Wraps a tick count as a distance.
    public init(ticks: Int64) {
        self.ticks = ticks
    }

    /// No distance.
    public static let zero = Distance(ticks: 0)

    /// A whole number of units, e.g. `whole(20, .metres)`.
    /// - Throws: `ValidationError.overflow` when the result does not fit in `Int64`.
    public static func whole(_ value: Int64, _ unit: LengthUnit) throws(ValidationError) -> Distance {
        Distance(ticks: try CheckedMath.multiply(value, unit.ticksPerUnit))
    }

    /// The 33⅓ preset: exactly one third of 100 units (10,000,000 ticks for metres).
    public static func oneThird(ofHundred unit: LengthUnit) -> Distance {
        // 100 × ticksPerUnit is divisible by 3 for both units, so this is exact. Both
        // constants are small literals (≤ 300,000 × 100), far from Int64's range.
        Distance(ticks: unit.ticksPerUnit * 100 / 3)
    }

    /// Orders by ticks: shorter distances first.
    public static func < (lhs: Distance, rhs: Distance) -> Bool {
        lhs.ticks < rhs.ticks
    }

    /// `self + other`. - Throws: `ValidationError.overflow`.
    public func adding(_ other: Distance) throws(ValidationError) -> Distance {
        Distance(ticks: try CheckedMath.add(ticks, other.ticks))
    }

    /// `self − other`, which may be negative. - Throws: `ValidationError.overflow`.
    public func subtracting(_ other: Distance) throws(ValidationError) -> Distance {
        Distance(ticks: try CheckedMath.subtract(ticks, other.ticks))
    }

    /// `self × factor`. - Throws: `ValidationError.overflow`.
    public func multiplied(by factor: Int64) throws(ValidationError) -> Distance {
        Distance(ticks: try CheckedMath.multiply(ticks, factor))
    }

    /// The absolute distance.
    /// - Throws: `.overflow` for `Int64.min` ticks, which has no positive counterpart.
    public var magnitude: Distance {
        get throws(ValidationError) { Distance(ticks: try CheckedMath.magnitude(ticks)) }
    }
}
