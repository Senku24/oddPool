/// The four once-only hints (design/onboarding/onboarding-plan.md §4). Raw values are stored; never rename them.
enum Hint: String, CaseIterable, Sendable {
    /// "That was the sample", after the first pick.
    case makeItYours
    /// What Start and Far mean, at the first Far finish.
    case wallsExplained
    /// Hold a workout for its actions, on Saved.
    case savedMenu
    /// How to add the widget, after the first pin.
    case widgetSteps
}
