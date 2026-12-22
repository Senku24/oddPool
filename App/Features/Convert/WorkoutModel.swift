import Foundation
import Observation
import OddPoolCore

/// Workout mode: up to 50 rows converted together, with the finish wall carried across rows.
@MainActor
@Observable
final class WorkoutModel {
    private(set) var pool: Pool
    private(set) var returnAfterEachRep: Bool
    private(set) var rows: [WorkoutRow]
    /// The workout's strategy; a row can override it.
    private(set) var strategy: Strategy
    /// True while the rows are the untouched sample or demo.
    private(set) var isSample: Bool
    /// The saved plan holding exactly this content; cleared by any change.
    private(set) var savedPlanId: UUID?
    /// The name of the plan these rows were copied from. Goes with the last row.
    private(set) var title: String?
    /// `nil` when there are no rows or conversion failed.
    private(set) var summary: PlanSummary?
    private(set) var conversionError: ValidationError?

    init(pool: Pool, returnAfterEachRep: Bool, draft: ConvertDraft.Workout) {
        self.pool = pool
        self.returnAfterEachRep = returnAfterEachRep
        rows = draft.rows
        strategy = draft.strategy
        isSample = draft.isSample
        title = draft.title
        recompute()
        savedPlanId = draft.savedPlanId
    }

    var draft: ConvertDraft.Workout {
        ConvertDraft.Workout(rows: rows, strategy: strategy, isSample: isSample, savedPlanId: savedPlanId, title: title)
    }

    /// What Deck's place in the workout depends on, set by set.
    var outline: [SetOutline] {
        zip(rows, summary?.rows ?? []).map { row, result in
            SetOutline(
                rowId: row.id, reps: result.converted.reps, lengthsPerRep: result.converted.lengthsPerRep)
        }
    }

    /// A workout holds up to 50 sets (plan.md §7.2).
    var isFull: Bool { rows.count >= InputLimits.rows.upperBound }

    /// The rows' unit when they share one, else the pool's; used for the planned total.
    var plannedUnit: LengthUnit { rows.sharedUnit ?? pool.unit }

    /// The wall a set begins at. `nil` asks for a new set at the end.
    func startWall(of id: WorkoutRow.ID?) -> Wall {
        guard let summary else { return .start }
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return summary.finishWall }
        return summary.rows[index].startWall
    }

    func markSaved(as planId: UUID) { savedPlanId = planId }

    /// Adds a row at the end. Does nothing when full; callers disable the action.
    func append(_ row: WorkoutRow) {
        guard !isFull else { return }
        rows.append(row)
        contentChanged()
    }

    func update(_ row: WorkoutRow) {
        guard let index = rows.firstIndex(where: { $0.id == row.id }), rows[index] != row else { return }
        rows[index] = row
        contentChanged()
    }

    func duplicate(_ id: WorkoutRow.ID) {
        guard !isFull, let index = rows.firstIndex(where: { $0.id == id }) else { return }
        rows.insert(WorkoutRow(label: rows[index].label, set: rows[index].set), at: index + 1)
        contentChanged()
    }

    func delete(_ id: WorkoutRow.ID) {
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return }
        rows.remove(at: index)
        contentChanged()
    }

    func move(from source: IndexSet, to destination: Int) {
        let before = rows
        rows.move(fromOffsets: source, toOffset: destination)
        if rows != before { contentChanged() }
    }

    /// Moves one row up (−1) or down (+1), for VoiceOver.
    func move(_ id: WorkoutRow.ID, by offset: Int) {
        guard let index = rows.firstIndex(where: { $0.id == id }), rows.indices.contains(index + offset) else { return }
        rows.swapAt(index, index + offset)
        contentChanged()
    }

    /// Replaces all rows with one carried over from Quick mode.
    func carry(_ row: WorkoutRow, strategy: Strategy) {
        rows = [row]
        self.strategy = strategy
        isSample = false
        title = nil
        recompute()
    }

    func setStrategy(_ newStrategy: Strategy) {
        guard newStrategy != strategy else { return }
        strategy = newStrategy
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

    private func contentChanged() {
        isSample = false
        if rows.isEmpty { title = nil }
        recompute()
    }

    private func recompute() {
        savedPlanId = nil
        summary = nil
        conversionError = nil
        guard !rows.isEmpty else { return }
        do {
            summary = try ConversionEngine.convert(
                Workout(rows: rows.map(\.set)), in: pool,
                options: ConversionOptions(strategy: strategy, returnAfterEachRep: returnAfterEachRep))
        } catch {
            conversionError = error
        }
    }
}
