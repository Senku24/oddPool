/// A change the swimmer must be told about (agents.md §3: no silent behavior).
public enum ConversionWarning: Hashable, Codable, Sendable {
    /// Match distance found no rep between half and 1.5 × the planned rep; Keep reps is shown.
    case matchDistanceUnavailable
    /// The number of reps changed.
    case repsChanged(from: Int, to: Int)
    /// The distance of each rep changed.
    case repDistanceChanged(from: Distance, to: Distance)
    /// Total rest across the set changed, in seconds, because the number of breaks changed.
    case aggregateRestChanged(fromSeconds: Int, toSeconds: Int)
    /// The total differs from the plan by more than 10%; flag it for review.
    case largeChange
}
