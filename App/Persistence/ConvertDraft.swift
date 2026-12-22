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
        var isSample: Bool
        /// The plan this content was last saved as; cleared by any change.
        var savedPlanId: UUID?
    }

    struct Workout: Hashable, Codable, Sendable {
        /// 0–50 rows; empty is a valid draft.
        var rows: [WorkoutRow]
        var strategy: Strategy
        var isSample: Bool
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
