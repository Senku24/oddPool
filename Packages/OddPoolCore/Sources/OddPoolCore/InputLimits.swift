/// Product bounds from app.md §05. Values outside are rejected inline, never clamped.
public enum InputLimits {
    /// Repetitions in one set.
    public static let reps: ClosedRange<Int> = 1...200
    /// Sets (rows) in one workout.
    public static let rows: ClosedRange<Int> = 1...50
    /// Rest between reps, in seconds.
    public static let restSeconds: ClosedRange<Int> = 0...600
    /// Pool length: 5–100 m equivalent, in ticks.
    public static let poolLengthTicks: ClosedRange<Int64> = 1_500_000...30_000_000
    /// Source distance per rep: 1–10,000 m equivalent, in ticks.
    public static let distancePerRepTicks: ClosedRange<Int64> = 300_000...3_000_000_000
}
