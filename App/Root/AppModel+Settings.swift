import Foundation

/// What Settings can do to the Live Activity. Erasing is in `AppModel`.
extension AppModel {
    /// Changes a Live Activity setting and applies it to one already on the Lock Screen.
    func setActivityPreferences(_ activity: WorkoutActivityPreferences) {
        preferences.activity = activity
        deck.updateActivity()
    }
}
