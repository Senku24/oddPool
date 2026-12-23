import OddPoolCore

@testable import OddPool

/// The example workout of app.md §03 and §05. Only the tests use it: the app starts empty (ADR 0009).
enum SampleWorkout {
    /// 20 m.
    static func pool() throws(ValidationError) -> Pool { try Pool(length: .whole(20, .metres), unit: .metres) }

    /// 8 × 50 m, 15 s rest.
    static func set() throws(ValidationError) -> SourceSet { try set(reps: 8, metres: 50, rest: 15) }

    /// 1,200 m in five parts.
    static func demoRows() throws(ValidationError) -> [WorkoutRow] {
        [
            WorkoutRow(label: "Warm-up", set: try set(reps: 1, metres: 200, rest: 0)),
            WorkoutRow(label: "Free", set: try set()),
            WorkoutRow(label: "Back", set: try set(reps: 4, metres: 100, rest: 20)),
            WorkoutRow(label: "Sprint", set: try set(reps: 4, metres: 25, rest: 30)),
            WorkoutRow(label: "Easy", set: try set(reps: 1, metres: 100, rest: 0)),
        ]
    }

    private static func set(reps: Int, metres: Int64, rest: Int) throws(ValidationError) -> SourceSet {
        try SourceSet(reps: reps, distancePerRep: .whole(metres, .metres), unit: .metres, restSeconds: rest)
    }
}

extension ConvertDraft {
    /// Quick mode with 8 × 50 m in a 20 m pool, and an empty workout.
    static func sample() throws(ValidationError) -> ConvertDraft {
        ConvertDraft(
            mode: .quick, pool: try SampleWorkout.pool(), returnAfterEachRep: false,
            quick: Quick(
                row: WorkoutRow(label: "Freestyle", set: try SampleWorkout.set()), choice: nil, isBlank: false),
            workout: Workout(rows: [], strategy: .keepReps), isEdited: false)
    }

    /// This draft with the five parts in Workout mode, keeping the distance.
    func loadingDemo() throws(ValidationError) -> ConvertDraft {
        var draft = self
        draft.mode = .workout
        draft.workout = Workout(
            rows: try SampleWorkout.demoRows(), strategy: .matchDistance, title: "Sample workout")
        return draft
    }
}

extension AppModel {
    /// Puts the five parts on screen.
    func loadDemo() throws { convert.replace(with: try convert.draft.loadingDemo()) }
}
