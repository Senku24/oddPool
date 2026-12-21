import Foundation
import OddPoolCore

/// What one row converted to when the plan was saved, so a later rules change cannot alter it silently.
struct ConfirmedResult: Hashable, Codable, Sendable {
    let rowId: UUID
    let reps: Int
    let lengthsPerRep: Int
    /// reps × lengthsPerRep × pool length.
    let actual: Distance
    let finishWall: Wall
}
