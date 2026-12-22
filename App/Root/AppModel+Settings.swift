import Foundation

/// What Settings can do to the draft and the Live Activity. Erasing is in `AppModel`.
extension AppModel {
    /// Puts the 8 × 50 m sample back on Convert, with Undo for anything the swimmer changed.
    func resetSample() {
        guard let sample = try? ConvertDraft.sample() else { return }
        replaceDraft(with: sample, message: String(localized: "draft.loaded.sample"))
        selectedTab = .convert
    }

    /// Changes a Live Activity setting and applies it to one already on the Lock Screen.
    func setActivityPreferences(_ activity: WorkoutActivityPreferences) {
        preferences.activity = activity
        deck.updateActivity()
    }
}
