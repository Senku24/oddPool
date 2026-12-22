import Foundation
import OddPoolCore

/// Replacing and undoing the Convert draft. Nothing the swimmer edited goes without Undo.
extension AppModel {
    /// Deletes a workout row and offers Undo, saying when the finish wall moved.
    func deleteRow(_ id: WorkoutRow.ID) {
        guard let index = convert.workout.rows.firstIndex(where: { $0.id == id }) else { return }
        let before = convert.draft
        let name = SetText.name(convert.workout.rows[index].label, position: index + 1)
        let oldWall = convert.workout.summary?.finishWall
        convert.editWorkout { $0.delete(id) }
        var message = String(localized: "workout.deleted.noWallChange \(name)")
        if index < convert.workout.rows.count, let last = convert.workout.rows.last,
            let wall = convert.workout.summary?.finishWall, wall != oldWall
        {
            let lastName = SetText.name(last.label, position: convert.workout.rows.count)
            message = String(localized: "workout.deleted \(name) \(lastName) \(WallText.name(wall))")
        }
        toast = Toast(message: message, undo: before, draft: convert.draft)
    }

    /// Loads the five-set demo into Workout mode.
    func loadDemo() {
        guard let draft = try? convert.draft.loadingDemo() else { return }
        replaceDraft(with: draft, message: String(localized: "draft.loaded.sample"))
        selectedTab = .convert
    }

    /// Starts an empty workout in the same pool. The Quick set and saved plans stay.
    func newWorkout() {
        let hadSets = !convert.workout.rows.isEmpty
        replaceDraft(with: convert.draft.startingNewWorkout(), message: String(localized: "draft.loaded.new"))
        // Nothing was replaced, so there is nothing to undo.
        if !hadSets { toast = nil }
    }

    /// Opens a saved plan's rows as a new draft; the plan itself stays as it is.
    func editCopy(of plan: SavedPlan) {
        replaceDraft(
            with: convert.draft.loadingCopy(of: plan), message: String(localized: "draft.loaded.copy \(plan.title)"))
        selectedTab = .convert
    }

    func undo() {
        guard let draft = toast?.undo else { return }
        let replaced = toast?.isDraftReplacement ?? false
        convert.replace(with: draft)
        toast = replaced ? Toast(message: String(localized: "draft.restored")) : nil
    }

    func dismissToast(_ id: Toast.ID) {
        if toast?.id == id { toast = nil }
    }

    func replaceDraft(with draft: ConvertDraft, message: String) {
        let before = convert.draft
        var draft = draft
        draft.isEdited = true
        convert.replace(with: draft)
        guard before.isEdited, before != draft else {
            toast = nil
            return
        }
        toast = Toast(
            message: String(localized: "draft.replaced \(message)"), undo: before, draft: convert.draft,
            isDraftReplacement: true)
    }
}
