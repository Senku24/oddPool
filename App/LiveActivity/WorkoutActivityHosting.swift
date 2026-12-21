import Foundation

/// The Live Activity left running, as found when the app launches.
struct RunningWorkoutActivity: Equatable, Sendable {
    let workoutId: UUID
    /// `nil` once done.
    let setNumber: Int?
    /// Not updated for a long time: the workout was abandoned.
    let isStale: Bool
}

/// Shows one workout Live Activity at a time. Injected so tests need no ActivityKit.
@MainActor
protocol WorkoutActivityHosting {
    var running: RunningWorkoutActivity? { get }
    /// Starts the activity, or updates the one already showing this workout.
    func show(_ attributes: WorkoutActivityAttributes, _ state: WorkoutActivityAttributes.ContentState) async
    /// Shows the done summary, which clears by itself after 15 minutes.
    func finish(_ state: WorkoutActivityAttributes.ContentState) async
    /// Removes every activity at once.
    func clear() async
}
