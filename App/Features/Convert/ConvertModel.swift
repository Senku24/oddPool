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
    /// True once the swimmer changed a set or loaded content; replacing the draft then offers Undo.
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

    /// Switches mode. Quick → Workout keeps the input (app.md §04) unless the workout already has
    /// rows of its own.
    func setMode(_ newMode: ConvertDraft.Mode) {
        guard newMode != mode else { return }
        if newMode == .workout { carryQuickIfUnused() }
        mode = newMode
    }

    /// "Add a set" in Quick mode: the quick set joins the workout, ready for another.
    func addQuickSetToWorkout() {
        carryQuickIfUnused()
        if !workout.rows.contains(where: { $0.id == quick.row.id }) {
            workout.append(quick.row)
            isEdited = true
        }
        mode = .workout
    }

    func update(pool: Pool) {
        quick.update(pool: pool)
        workout.update(pool: pool)
    }

    func setReturnAfterEachRep(_ isOn: Bool) {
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
        guard workoutIsUnused else { return }
        workout.carry(quick.row, strategy: quick.choice ?? .keepReps, isSample: quick.isSample)
        lastCarried = quick.row
    }
}
