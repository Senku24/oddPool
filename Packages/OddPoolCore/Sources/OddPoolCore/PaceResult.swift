/// A pace: whole seconds to swim `reference` at a steady speed.
public struct PaceResult: Hashable, Sendable {
    /// Seconds per `reference`, rounded to the nearest second (halves up).
    public let totalSeconds: Int
    /// The distance the pace is quoted per, e.g. 100 m or one pool length.
    public let reference: Distance

    /// Whole minutes of `totalSeconds`.
    public var minutes: Int { totalSeconds / 60 }
    /// Seconds after the whole minutes, 0–59.
    public var seconds: Int { totalSeconds % 60 }
}
