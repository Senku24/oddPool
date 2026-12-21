/// A whole workout converted to one pool, with totals and the final wall.
public struct PlanSummary: Hashable, Sendable {
    /// The rows in swim order. The first starts at `Wall.start`.
    public let rows: [ConvertedRow]
    /// Sum of the planned totals.
    public let originalDistance: Distance
    /// Sum of the converted totals.
    public let actualDistance: Distance
    /// `actualDistance − originalDistance`.
    public let delta: Distance
    /// Lengths in the whole workout.
    public let totalLengths: Int
    /// The wall the workout ends at.
    public let finishWall: Wall

    /// True when any row has a change to disclose.
    public var hasWarnings: Bool { rows.contains { !$0.converted.warnings.isEmpty } }
}
