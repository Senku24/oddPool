import Foundation
import OddPoolCore

@testable import OddPool

/// The five-set sample in a 20 m pool keeping the distance (app.md §05): Warm-up 1×10, Free 10×2,
/// Back 4×5, Sprint 5×1, Easy 1×5.
enum DeckFixtures {
    static let now = Date(timeIntervalSince1970: 1_700_000_000)

    static func plan(strategy: Strategy = .matchDistance, metres: Int64 = 20) throws -> SavedPlan {
        try SavedPlan(
            title: "Sample workout", pool: ConvertFixtures.pool(metres), rows: SampleWorkout.demoRows(),
            strategy: strategy, returnAfterEachRep: false, now: now)
    }

    /// 8 × 100 m swum in a 25 yd pool: 8 × 4 lengths, 100 yd each.
    static func yardPoolPlan() throws -> SavedPlan {
        try SavedPlan(
            title: "Coach", pool: ConvertFixtures.yardPool(),
            rows: [
                WorkoutRow(label: "Free", set: ConvertFixtures.set(reps: 8, metres: 100)),
                WorkoutRow(label: "Easy", set: ConvertFixtures.set(reps: 2, metres: 100)),
            ],
            strategy: .keepReps, returnAfterEachRep: false, now: now)
    }
}
