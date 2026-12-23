/// What is shown once: the walkthrough and the two hints. Raw values are stored; never rename them.
/// Phones can also hold `makeItYours` and `wallsExplained`, which the walkthrough replaced.
enum Hint: String, CaseIterable, Sendable {
    /// The four first-time steps.
    case walkthrough
    /// Hold a workout for its actions, on Saved.
    case savedMenu
    /// How to add the widget, after the first pin.
    case widgetSteps
}
