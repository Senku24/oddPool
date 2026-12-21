import Foundation
import OddPoolCore

@testable import OddPool

/// The five-set sample in a 20 m pool with Match distance (app.md §05): Warm-up 1×10, Free 10×2,
/// Back 4×5, Sprint 5×1, Easy 1×5.
enum DeckFixtures {
    static let now = Date(timeIntervalSince1970: 1_700_000_000)

    static func plan(strategy: Strategy = .matchDistance, metres: Int64 = 20) throws -> SavedPlan {
        try SavedPlan(
            title: "Sample workout", pool: ConvertFixtures.pool(metres), rows: SampleWorkout.demoRows(),
            strategy: strategy, returnAfterEachRep: false, now: now)
    }
}
