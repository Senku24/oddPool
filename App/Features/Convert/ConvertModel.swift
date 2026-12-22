import Foundation
import Observation
import OddPoolCore

/// The whole Convert tab: Quick and Workout modes sharing one pool and one return setting.
@MainActor
@Observable
final class ConvertModel {
    private(set) var mode: ConvertDraft.Mode
    private(set) var quick: QuickConvertModel
    private(set) var workout: WorkoutModel
    /// True once the swimmer changed a set, the pool or Return, or loaded content; replacing the draft
    /// then offers Undo.
    private(set) var isEdited: Bool

    init(draft: ConvertDraft) {
        mode = draft.mode
        isEdited = draft.isEdited
        quick = QuickConvertModel(
            pool: draft.pool, returnAfterEachRep: draft.returnAfterEachRep, draft: draft.quick)
        workout = WorkoutModel(
            pool: draft.pool, returnAfterEachRep: draft.returnAfterEachRep, draft: draft.workout)
    }

    var pool: Pool { quick.pool }
    var returnAfterEachRep: Bool { quick.returnAfterEachRep }

    var draft: ConvertDraft {
        ConvertDraft(
            mode: mode, pool: pool, returnAfterEachRep: returnAfterEachRep, quick: quick.draft,
            workout: workout.draft, isEdited: isEdited)
    }

    func replace(with draft: ConvertDraft) {
        mode = draft.mode
        isEdited = draft.isEdited
        quick = QuickConvertModel(
            pool: draft.pool, returnAfterEachRep: draft.returnAfterEachRep, draft: draft.quick)
        workout = WorkoutModel(
            pool: draft.pool, returnAfterEachRep: draft.returnAfterEachRep, draft: draft.workout)
    }

    /// Switches mode. Quick → Workout keeps the swimmer's set (app.md §04) unless the workout already
    /// has rows of its own. The untouched sample is not theirs, so it stays behind.
    func setMode(_ newMode: ConvertDraft.Mode) {
        guard newMode != mode else { return }
        if newMode == .workout { carryQuickIfUnused() }
        mode = newMode
    }

    /// "Add a set" in Quick mode: the swimmer's quick set joins the workout, ready for another.
    func addQuickSetToWorkout() {
        carryQuickIfUnused()
        if !quick.isSample, !workout.rows.contains(where: { $0.id == quick.row.id }) {
            workout.append(quickRowForWorkout)
            isEdited = true
        }
        mode = .workout
    }

    /// The quick set with its picked strategy, where following the workout would change the result.
    private var quickRowForWorkout: WorkoutRow {
        let row = quick.row
        guard let picked = quick.selected, let result = quick.result else { return row }
        let followed = result.converted(for: workout.strategy)
        guard (picked.reps, picked.lengthsPerRep) != (followed.reps, followed.lengthsPerRep),
            let set = try? row.set.following(picked.strategy)
        else { return row }
        return WorkoutRow(id: row.id, label: row.label, set: set)
    }

    func update(pool: Pool) {
        if pool != self.pool { isEdited = true }
        quick.update(pool: pool)
        workout.update(pool: pool)
    }

    func setReturnAfterEachRep(_ isOn: Bool) {
        if isOn != returnAfterEachRep { isEdited = true }
        quick.setReturnAfterEachRep(isOn)
        workout.setReturnAfterEachRep(isOn)
    }

    func updateQuick(set: SourceSet, label: String?) {
        let before = quick.row
        quick.update(set: set, label: label)
        if quick.row != before { isEdited = true }
    }

    /// Changes the workout's rows and marks the draft as the swimmer's own.
    func editWorkout(_ change: (WorkoutModel) -> Void) {
        let before = workout.rows
        change(workout)
        if workout.rows != before { isEdited = true }
    }

    /// True when the workout is empty or holds only an unchanged row carried from Quick mode.
    private var workoutIsUnused: Bool {
        workout.rows.isEmpty || (workout.rows.count == 1 && workout.rows.first == lastCarried)
    }

    private var lastCarried: WorkoutRow?

    private func carryQuickIfUnused() {
        guard workoutIsUnused, !quick.isSample else { return }
        workout.carry(quick.row, strategy: quick.choice ?? .keepReps)
        lastCarried = quick.row
    }
}

extension SourceSet {
    /// The same set with its own strategy.
    fileprivate func following(_ strategy: Strategy) throws(ValidationError) -> SourceSet {
        try SourceSet(
            reps: reps, distancePerRep: distancePerRep, unit: unit, restSeconds: restSeconds,
            strategyOverride: strategy)
    }
}
