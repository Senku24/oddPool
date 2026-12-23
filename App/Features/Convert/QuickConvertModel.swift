import Foundation
import Observation
import OddPoolCore

/// Quick mode: one set in one pool, both strategies side by side until the swimmer picks one
/// (design.md §8). Nothing is preselected while there is a choice.
///
/// Holds no haptics, store or clock: input and strategy changes never play feedback (P4-07).
@MainActor
@Observable
final class QuickConvertModel {
    private(set) var pool: Pool
    /// The set as written, with its label.
    private(set) var row: WorkoutRow
    var set: SourceSet { row.set }
    /// The saved plan holding exactly this content; cleared by any change.
    private(set) var savedPlanId: UUID?
    /// True until the swimmer enters a set. The row is then a placeholder that nothing shows or uses.
    private(set) var isBlank: Bool
    private(set) var returnAfterEachRep = false
    /// The swimmer's pick, kept across input changes. `nil` on first load.
    private(set) var choice: Strategy?
    /// Both strategies; `nil` only if conversion failed.
    private(set) var result: QuickConvertResult?
    /// Set when conversion failed (arithmetic overflow); the screen shows it instead of a result.
    private(set) var conversionError: ValidationError?
    /// Changes whenever the displayed result changes, so the lane restarts or cancels its motion.
    private(set) var resultRevision = 0

    /// Restores a draft.
    init(pool: Pool, returnAfterEachRep: Bool, draft: ConvertDraft.Quick) {
        self.pool = pool
        self.returnAfterEachRep = returnAfterEachRep
        row = draft.row
        choice = draft.choice
        isBlank = draft.isBlank
        recompute()
        savedPlanId = draft.savedPlanId
    }

    var draft: ConvertDraft.Quick {
        ConvertDraft.Quick(row: row, choice: choice, isBlank: isBlank, savedPlanId: savedPlanId)
    }

    /// The result to show as chosen: the only one there is, or the swimmer's pick.
    var selected: ConvertedSet? {
        guard !isBlank, let result else { return nil }
        if result.isSettled { return result.keep }
        guard let choice else { return nil }
        return result.converted(for: choice)
    }

    /// Save stays disabled until there is a chosen result (design.md §8).
    var canSave: Bool { selected != nil }

    func choose(_ strategy: Strategy) {
        guard choice != strategy else { return }
        choice = strategy
        savedPlanId = nil
        resultRevision += 1
    }

    func markSaved(as planId: UUID) { savedPlanId = planId }

    /// Replaces the set. It gets a new identity, so adding it to a workout never overwrites the
    /// earlier version there.
    func update(set newSet: SourceSet, label: String? = nil) {
        let newRow = WorkoutRow(label: label, set: newSet)
        guard isBlank || newRow.set != row.set || newRow.label != row.label else { return }
        row = newRow
        isBlank = false
        recompute()
    }

    func update(pool newPool: Pool) {
        guard newPool != pool else { return }
        pool = newPool
        recompute()
    }

    func setReturnAfterEachRep(_ isOn: Bool) {
        guard isOn != returnAfterEachRep else { return }
        returnAfterEachRep = isOn
        recompute()
    }

    private func recompute() {
        savedPlanId = nil
        do {
            let keep = try ConversionEngine.convert(
                set, in: pool, options: ConversionOptions(strategy: .keepReps, returnAfterEachRep: returnAfterEachRep))
            let match = try ConversionEngine.convert(
                set, in: pool,
                options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: returnAfterEachRep))
            result = QuickConvertResult(keep: keep, match: match)
            conversionError = nil
        } catch {
            result = nil
            conversionError = error
        }
        resultRevision += 1
    }
}
