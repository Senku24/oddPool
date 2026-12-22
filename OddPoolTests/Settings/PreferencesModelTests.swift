import Foundation
import Testing

@testable import OddPool

/// The switches in Settings survive a relaunch and can be reset.
@MainActor
@Suite("Preferences")
struct PreferencesModelTests {
    private let defaults = HintFixtures.defaults()

    @Test("A first launch uses metres, haptics and full effects, with the workout on the Lock Screen")
    func firstLaunch() {
        let preferences = PreferencesModel(defaults: defaults)
        #expect(preferences.defaultUnit == .metres && preferences.playsHaptics && !preferences.reducesEffects)
        #expect(preferences.activity == WorkoutActivityPreferences(isShown: true, hidesSetNames: false))
    }

    @Test("Every change is stored at once; erasing goes back to a first launch and leaves no keys")
    func changes() {
        let preferences = PreferencesModel(defaults: defaults)
        preferences.defaultUnit = .yards
        preferences.playsHaptics = false
        preferences.reducesEffects = true
        preferences.activity = WorkoutActivityPreferences(isShown: false, hidesSetNames: true)

        let relaunched = PreferencesModel(defaults: defaults)
        #expect(relaunched.defaultUnit == .yards && !relaunched.playsHaptics && relaunched.reducesEffects)
        #expect(relaunched.activity == WorkoutActivityPreferences(isShown: false, hidesSetNames: true))

        relaunched.erase()
        #expect(relaunched.defaultUnit == .metres && relaunched.playsHaptics && !relaunched.reducesEffects)
        for key in ["oddpool.units", "oddpool.haptics", "oddpool.reducedEffects"] + WorkoutActivityPreferences.keys {
            #expect(defaults.object(forKey: key) == nil)
        }
    }
}
