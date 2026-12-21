/// How a set is fitted to the pool (app.md §05).
public enum Strategy: String, Codable, Sendable, CaseIterable {
    /// Keep the number of reps; change each rep's distance. The default.
    case keepReps
    /// Change the number of reps (half to double) to land nearest the planned total.
    case matchDistance
}
