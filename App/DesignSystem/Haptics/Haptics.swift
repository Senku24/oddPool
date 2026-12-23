import SwiftUI

/// One success on Save, Pin and Done (design.md §10).
///
/// Never per keystroke, never from the Live Activity. Injected so tests can count calls. The only other
/// haptics are the light tap of a card or button (`PressFeedback`) and the tick of a number ruler
/// (`NumberRuler`).
@MainActor
protocol Haptics {
    /// One success haptic, if the user has haptics on.
    func success()
}

extension EnvironmentValues {
    /// The Haptics setting, for button taps and the tick of a number ruler.
    @Entry var playsHaptics = true
}
