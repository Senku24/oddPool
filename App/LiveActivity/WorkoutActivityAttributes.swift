import ActivityKit
import Foundation
import OddPoolCore

/// What the workout Live Activity shows (ADR 0004). Extension-safe: compiled into the app and the
/// widget extension. Never holds a pool name or notes.
struct WorkoutActivityAttributes: ActivityAttributes, Hashable {
    /// The set showing in Deck.
    struct CurrentSet: Codable, Hashable, Sendable {
        let number: Int
        /// The label, or "Set 2" when names are hidden.
        let name: String
        let reps: Int
        /// One rep's distance as text, e.g. "40", with its short unit "m".
        let distance: String
        let unit: String
        /// "40 metres".
        let spokenDistance: String
        let lengthsPerRep: Int
        let restSeconds: Int
        let startWall: Wall
        let finishWall: Wall
        /// Lengths in finished sets only.
        let lengthsDone: Int
        /// "Back 4 × 100 m"; `nil` on the last set.
        let next: String?

        /// The whole set as a lane, shortened as always, so it ends at `finishWall`.
        var lane: LaneRoute { LaneRoute(lengths: reps * lengthsPerRep, startingAt: startWall) }
    }

    struct ContentState: Codable, Hashable, Sendable {
        /// `nil` once the workout is done.
        let current: CurrentSet?
    }

    let workoutId: UUID
    let setCount: Int
    let totalLengths: Int
    /// "1,200", with its short unit.
    let totalDistance: String
    let totalUnit: String
    /// The pool's length, "20 m". Never its name.
    let pool: String
    let finishWall: Wall
}
