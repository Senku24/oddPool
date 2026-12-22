import Foundation

/// The two Live Activity settings (strings.md §12A). `PreferencesModel` writes them.
struct WorkoutActivityPreferences: Equatable, Sendable {
    /// "Show workout on Lock Screen".
    var isShown = true
    /// "Hide set names there".
    var hidesSetNames = false

    static let isShownKey = "showsWorkoutOnLockScreen"
    static let hidesSetNamesKey = "hidesSetNamesOnLockScreen"
    static let keys = [isShownKey, hidesSetNamesKey]

    init(isShown: Bool = true, hidesSetNames: Bool = false) {
        self.isShown = isShown
        self.hidesSetNames = hidesSetNames
    }

    init(defaults: UserDefaults) {
        isShown = defaults.object(forKey: Self.isShownKey) as? Bool ?? true
        hidesSetNames = defaults.bool(forKey: Self.hidesSetNamesKey)
    }

    func store(in defaults: UserDefaults) {
        defaults.set(isShown, forKey: Self.isShownKey)
        defaults.set(hidesSetNames, forKey: Self.hidesSetNamesKey)
    }
}
