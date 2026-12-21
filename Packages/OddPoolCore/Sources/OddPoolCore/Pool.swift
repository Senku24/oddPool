/// The pool a swimmer is converting a workout to.
public struct Pool: Hashable, Codable, Sendable {
    /// One length (wall to wall), 5–100 m equivalent.
    public let length: Distance
    /// The unit the pool is labelled in; used for display only.
    public let unit: LengthUnit

    /// - Throws: `ValidationError.outOfRange(.poolLength)` outside 5–100 m equivalent.
    public init(length: Distance, unit: LengthUnit) throws(ValidationError) {
        guard InputLimits.poolLengthTicks.contains(length.ticks) else { throw .outOfRange(.poolLength) }
        self.length = length
        self.unit = unit
    }
}

extension Pool {
    private enum CodingKeys: String, CodingKey { case length, unit }

    /// Decodes through the validating initializer, so stored data cannot bypass `InputLimits`.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            length: container.decode(Distance.self, forKey: .length),
            unit: container.decode(LengthUnit.self, forKey: .unit)
        )
    }
}
