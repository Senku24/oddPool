/// An input the app validates, so an error can focus the field that needs correcting.
public enum InputField: String, Codable, Sendable, CaseIterable {
    case poolLength
    case distancePerRep
    case reps
    case rows
    case rest
    /// Pace time, in seconds.
    case duration
    /// Distance entered on the Pace screen.
    case paceDistance
}
