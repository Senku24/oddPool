/// One row of a workout as the coach wrote it: reps × distance with fixed rest between reps.
public struct SourceSet: Hashable, Codable, Sendable {
    /// Repetitions, 1–200.
    public let reps: Int
    /// Distance of one rep, 1–10,000 m equivalent.
    public let distancePerRep: Distance
    /// The unit the coach used; display only.
    public let unit: LengthUnit
    /// Rest between reps in seconds, 0–600. Rest happens between reps only.
    public let restSeconds: Int
    /// Overrides the workout's strategy for this row, or `nil` to follow it.
    public let strategyOverride: Strategy?

    /// - Throws: `ValidationError.outOfRange` for reps, distance per rep or rest.
    public init(
        reps: Int,
        distancePerRep: Distance,
        unit: LengthUnit,
        restSeconds: Int,
        strategyOverride: Strategy? = nil
    ) throws(ValidationError) {
        guard InputLimits.reps.contains(reps) else { throw .outOfRange(.reps) }
        guard InputLimits.distancePerRepTicks.contains(distancePerRep.ticks) else {
            throw .outOfRange(.distancePerRep)
        }
        guard InputLimits.restSeconds.contains(restSeconds) else { throw .outOfRange(.rest) }
        totalDistance = try distancePerRep.multiplied(by: Int64(reps))
        self.reps = reps
        self.distancePerRep = distancePerRep
        self.unit = unit
        self.restSeconds = restSeconds
        self.strategyOverride = strategyOverride
    }

    /// Planned total, reps × distance per rep, computed with checked arithmetic at init.
    public let totalDistance: Distance
}

extension SourceSet {
    /// Keys follow plan.md §8.2 `sourceRows`.
    private enum CodingKeys: String, CodingKey {
        case reps
        case distancePerRep = "distance"
        case unit, restSeconds, strategyOverride
    }

    /// Decodes through the validating initializer, so stored data cannot bypass `InputLimits`.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(
            reps: container.decode(Int.self, forKey: .reps),
            distancePerRep: container.decode(Distance.self, forKey: .distancePerRep),
            unit: container.decode(LengthUnit.self, forKey: .unit),
            restSeconds: container.decode(Int.self, forKey: .restSeconds),
            strategyOverride: container.decodeIfPresent(Strategy.self, forKey: .strategyOverride)
        )
    }
}
