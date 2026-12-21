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

    /// The five-set demo (app.md §03), shown with Match distance in a 20 m pool.
    static func demoRows() throws(ValidationError) -> [WorkoutRow] {
        [
            try row("sample.row.warmUp", reps: 1, metres: 200, rest: 0),
            try row("sample.row.free", reps: 8, metres: 50, rest: 15),
            try row("sample.row.back", reps: 4, metres: 100, rest: 20),
            try row("sample.row.sprint", reps: 4, metres: 25, rest: 30),
            try row("sample.row.easy", reps: 1, metres: 100, rest: 0),
        ]
    }

    private static func row(_ label: String.LocalizationValue, reps: Int, metres: Int64, rest: Int)
        throws(ValidationError) -> WorkoutRow
    {
        WorkoutRow(
            label: String(localized: label),
            set: try SourceSet(reps: reps, distancePerRep: .whole(metres, .metres), unit: .metres, restSeconds: rest))
    }
}

extension ConvertDraft {
    /// The first-run draft: Quick mode with the sample, and an empty workout.
    static func sample() throws(ValidationError) -> ConvertDraft {
        ConvertDraft(
            mode: .quick, pool: try SampleWorkout.pool(), returnAfterEachRep: false,
            quick: Quick(
                row: WorkoutRow(label: String(localized: "sample.quick.label"), set: try SampleWorkout.set()),
                choice: nil, isSample: true),
            workout: Workout(rows: [], strategy: .keepReps, isSample: false), isEdited: false)
    }

    /// This draft with the five-set demo in Workout mode.
    func loadingDemo() throws(ValidationError) -> ConvertDraft {
        var draft = self
        draft.mode = .workout
        draft.pool = try SampleWorkout.pool()
        draft.returnAfterEachRep = false
        draft.workout = Workout(rows: try SampleWorkout.demoRows(), strategy: .matchDistance, isSample: true)
        return draft
    }

    /// This draft with a saved plan's rows and settings as a new, unsaved workout.
    func loadingCopy(of plan: SavedPlan) -> ConvertDraft {
        var draft = self
        draft.mode = .workout
        draft.pool = plan.pool
        draft.returnAfterEachRep = plan.returnAfterEachRep
        draft.workout = Workout(rows: plan.sourceRows, strategy: plan.strategy, isSample: false)
        return draft
    }
}
