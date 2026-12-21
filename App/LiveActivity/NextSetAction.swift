import Foundation

/// What the Live Activity's button does, registered by the app when it launches. The widget
/// extension compiles the type but never runs it.
struct NextSetAction: Sendable {
    /// Finishes the given set (1-based) of the given workout.
    let perform: @MainActor @Sendable (_ workoutId: UUID, _ setNumber: Int) async -> Void
}
