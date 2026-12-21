/// The only haptic OddPool plays: one success on Save, Pin and Done (design.md §10).
///
/// Never per keystroke, never on Next set, never from the Live Activity. Injected so tests
/// can count calls.
@MainActor
protocol Haptics {
    /// One success haptic, if the user has haptics on.
    func success()
}
