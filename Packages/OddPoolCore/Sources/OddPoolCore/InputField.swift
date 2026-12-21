/// An input the app validates, so an error can focus the field that needs correcting.
public enum InputField: String, Codable, Sendable, CaseIterable {
    /// Pool length, 5–100 m equivalent.
    case poolLength
    /// Distance of one rep.
    case distancePerRep
    /// Number of reps in a set.
    case reps
    /// Number of rows in a workout.
    case rows
    /// Rest between reps, in seconds.
    case rest
    /// Pace time, in seconds.
    case duration
    /// Distance entered on the Pace screen.
    case paceDistance
}
