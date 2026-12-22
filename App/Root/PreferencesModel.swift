import Foundation
import Observation
import OddPoolCore

/// The switches in Settings, kept in `UserDefaults` (plan.md §8.1). Each change is stored at once.
@MainActor
@Observable
final class PreferencesModel {
    static let unitKey = "oddpool.units"
    static let hapticsKey = "oddpool.haptics"
    static let reducedEffectsKey = "oddpool.reducedEffects"

    /// The unit new pools, new workouts and Pace start in.
    var defaultUnit: LengthUnit { didSet { defaults.set(defaultUnit.rawValue, forKey: Self.unitKey) } }
    var playsHaptics: Bool { didSet { defaults.set(playsHaptics, forKey: Self.hapticsKey) } }
    /// Calmer animations and no halftone, on top of what iOS asks for.
    var reducesEffects: Bool { didSet { defaults.set(reducesEffects, forKey: Self.reducedEffectsKey) } }
    /// The two Live Activity settings.
    var activity: WorkoutActivityPreferences { didSet { activity.store(in: defaults) } }

    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
        defaultUnit = defaults.string(forKey: Self.unitKey).flatMap(LengthUnit.init(rawValue:)) ?? .metres
        playsHaptics = defaults.object(forKey: Self.hapticsKey) as? Bool ?? true
        reducesEffects = defaults.bool(forKey: Self.reducedEffectsKey)
        activity = WorkoutActivityPreferences(defaults: defaults)
    }

    /// Erase all data: back to a first launch.
    func erase() {
        defaultUnit = .metres
        playsHaptics = true
        reducesEffects = false
        activity = WorkoutActivityPreferences()
        for key in [Self.unitKey, Self.hapticsKey, Self.reducedEffectsKey] + WorkoutActivityPreferences.keys {
            defaults.removeObject(forKey: key)
        }
    }
}
