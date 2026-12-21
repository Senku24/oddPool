/// A unit a swimmer reads distances in.
///
/// Every distance is stored as integer ticks (`Distance`); a unit only says how many
/// ticks make one of it, so metres and yards convert exactly (app.md §05).
public enum LengthUnit: String, Codable, Sendable, CaseIterable {
    /// Metres; 300,000 ticks each.
    case metres = "m"
    /// Yards (0.9144 m); 274,320 ticks each.
    case yards = "yd"

    /// Ticks in one whole unit: 300,000 per metre, 274,320 per yard (1 yd = 0.9144 m).
    public var ticksPerUnit: Int64 {
        switch self {
        case .metres: 300_000
        case .yards: 274_320
        }
    }
}
