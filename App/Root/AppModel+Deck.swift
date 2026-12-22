import Foundation
import OddPoolCore

/// Opening workouts in Deck: saved ones, and what Convert shows without saving it (app.md §03).
extension AppModel {
    /// What Convert shows now, as a workout. Used to save it, and to swim or share it unsaved.
    func shownWorkout(id: UUID, text: DistanceText) -> SavedPlan? {
        let rows: [WorkoutRow]
        let strategy: Strategy
        let isSample: Bool
        var title: String?
        switch convert.mode {
        case .quick:
            guard convert.quick.canSave else { return nil }
            rows = [convert.quick.row]
            strategy = convert.quick.selected?.strategy ?? .keepReps
            isSample = convert.quick.isSample
        case .workout:
            rows = convert.workout.rows
            strategy = convert.workout.strategy
            isSample = convert.workout.isSample
            title = convert.workout.title
        }
        return try? SavedPlan(
            id: id,
            title: title ?? PlanTitle.suggested(rows: rows, pool: convert.pool, isSample: isSample, text: text),
            pool: convert.pool, rows: rows, strategy: strategy, returnAfterEachRep: convert.returnAfterEachRep,
            now: now())
    }

    /// The saved plan for what Convert shows, else an unsaved workout. The unsaved one takes its first
    /// row's id, which the draft keeps, so Deck finds its place again after a relaunch.
    func workoutToSwim(text: DistanceText) -> SavedPlan? {
        currentPlan ?? unsavedId.flatMap { shownWorkout(id: $0, text: text) }
    }

    /// A saved plan, or the unsaved workout on Convert.
    func plan(withId id: UUID) -> SavedPlan? {
        library.plans.first { $0.id == id } ?? (id == unsavedId ? shownWorkout(id: id, text: DistanceText()) : nil)
    }

    /// Opens what Convert shows in Deck, without saving it.
    func openShownWorkout(text: DistanceText) {
        guard let plan = workoutToSwim(text: text) else { return }
        hints.markSeen(.makeItYours)
        deck.open(plan)
    }

    /// The Lock Screen button. iOS may have to launch the app for it, so the files are read first.
    func finishSet(_ setNumber: Int, of workoutId: UUID) async {
        await load()
        deck.finishSet(setNumber, of: workoutId)
        await deck.finishWriting()
    }

    /// Call after a change on Convert. An unsaved workout keeps the place it was left at only while
    /// every set up to there is the same; otherwise Deck would resume on another set.
    func forgetChangedDeckPosition() {
        let (old, new) = (checkedOutline, convert.workout.outline)
        checkedOutline = new
        guard old != new, let id = old.first?.rowId else { return }
        deck.forgetPosition(for: id) { index in old.prefix(index + 1) != new.prefix(index + 1) }
    }

    /// Keeps Deck places for workouts that still exist. Skipped while a library file cannot be
    /// opened, because its workouts may come back.
    func forgetOldDeckPositions() {
        guard unopenedLibraryFile == nil else { return }
        deck.keepPositions(for: Set(library.plans.map(\.id) + [unsavedId].compactMap { $0 }))
    }

    private var unsavedId: UUID? {
        convert.mode == .quick ? convert.quick.row.id : convert.workout.rows.first?.id
    }
}
