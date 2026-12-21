import OddPoolCore

/// The first-run sample (app.md §03): 8 × 50 m freestyle, 15 s rest, in a 20 m pool.
enum SampleWorkout {
    /// 20 m.
    static func pool() throws(ValidationError) -> Pool {
        try Pool(length: .whole(20, .metres), unit: .metres)
    }

    /// 8 × 50 m, 15 s rest.
    static func set() throws(ValidationError) -> SourceSet {
        try SourceSet(reps: 8, distancePerRep: .whole(50, .metres), unit: .metres, restSeconds: 15)
    }
}
