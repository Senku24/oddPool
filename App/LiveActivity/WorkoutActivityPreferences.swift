import Foundation

/// The two Live Activity settings (strings.md §12A). Settings writes them in P8-02.
struct WorkoutActivityPreferences: Equatable, Sendable {
    /// "Show workout on Lock Screen".
    var isShown = true
    /// "Hide set names there".
    var hidesSetNames = false

    static let isShownKey = "showsWorkoutOnLockScreen"
    static let hidesSetNamesKey = "hidesSetNamesOnLockScreen"

    init(isShown: Bool = true, hidesSetNames: Bool = false) {
        self.isShown = isShown
        self.hidesSetNames = hidesSetNames
    }

    init(defaults: UserDefaults) {
        isShown = defaults.object(forKey: Self.isShownKey) as? Bool ?? true
        hidesSetNames = defaults.bool(forKey: Self.hidesSetNamesKey)
    }
}
