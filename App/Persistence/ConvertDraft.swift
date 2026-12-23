import Foundation
import OddPoolCore

/// Everything on the Convert tab, in `draft.json`, restored on a cold start.
struct ConvertDraft: Hashable, Codable, Sendable, VersionedFile {
    static let currentSchemaVersion = 2
    /// Version 2 added `workout.title`, which may be missing.
    static let migrations: [Int: SchemaMigrator.Step] = [1: SchemaMigrator.renumbered(to: 2)]

    enum Mode: String, Codable, Sendable, CaseIterable {
        case quick, workout
    }

    struct Quick: Hashable, Codable, Sendable {
        var row: WorkoutRow
        /// `nil` until the swimmer picks one.
        var choice: Strategy?
        /// True until the swimmer enters a set; `row` is then only a placeholder. Stored as `isSample`,
        /// its name while a sample filled this place, so an untouched sample opens as blank.
        var isBlank: Bool
        /// The plan this content was last saved as; cleared by any change.
        var savedPlanId: UUID?

        private enum CodingKeys: String, CodingKey {
            case row, choice, savedPlanId
            case isBlank = "isSample"
        }
    }

    struct Workout: Hashable, Codable, Sendable {
        /// 0–50 rows; empty is a valid draft.
        var rows: [WorkoutRow]
        var strategy: Strategy
        /// True only in files from versions that could load a sample workout; see `withoutSample()`.
        var isSample = false
        var savedPlanId: UUID?
        /// The name of the plan this is a copy of; saving uses it.
        var title: String?
    }

    private(set) var schemaVersion = ConvertDraft.currentSchemaVersion
    var mode: Mode
    var pool: Pool
    var returnAfterEachRep: Bool
    var quick: Quick
    var workout: Workout
    /// True once the swimmer changed something, so replacing the draft offers Undo.
    var isEdited: Bool
}
