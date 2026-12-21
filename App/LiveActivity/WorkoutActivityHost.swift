import ActivityKit
import Foundation

/// Runs the workout Live Activity through ActivityKit: local updates only, no push, no alerts.
///
/// If iOS refuses one (turned off in Settings, too many running), Deck works on without it.
@MainActor
final class WorkoutActivityHost: WorkoutActivityHosting {
    private typealias WorkoutActivity = Activity<WorkoutActivityAttributes>

    /// How long the done summary stays on the Lock Screen (ADR 0004).
    private static let summaryDuration: TimeInterval = 15 * 60
    /// A set that has not changed for this long is no longer current.
    private static let staleAfter: TimeInterval = 2 * 60 * 60

    var running: RunningWorkoutActivity? {
        guard let activity = Self.live.first else { return nil }
        return RunningWorkoutActivity(
            workoutId: activity.attributes.workoutId, setNumber: activity.content.state.current?.number,
            isStale: activity.activityState == .stale || (activity.content.staleDate.map { $0 < .now } ?? false))
    }

    func show(_ attributes: WorkoutActivityAttributes, _ state: WorkoutActivityAttributes.ContentState) async {
        let staleDate = Date.now + Self.staleAfter
        if await Self.update(attributes, state, staleDate: staleDate) { return }
        await Self.endAll()
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        _ = try? WorkoutActivity.request(
            attributes: attributes, content: ActivityContent(state: state, staleDate: staleDate), pushType: nil)
    }

    func finish(_ state: WorkoutActivityAttributes.ContentState) async {
        await Self.endLive(showing: state, until: .now + Self.summaryDuration)
    }

    func clear() async { await Self.endAll() }

    // `Activity` is not `Sendable`, so each of these finds and changes it off the main actor.

    /// Updates the activity already showing this workout. `false` when there is none.
    nonisolated private static func update(
        _ attributes: WorkoutActivityAttributes, _ state: WorkoutActivityAttributes.ContentState, staleDate: Date
    ) async -> Bool {
        guard let activity = live.first(where: { $0.attributes == attributes }) else { return false }
        await activity.update(ActivityContent(state: state, staleDate: staleDate))
        return true
    }

    nonisolated private static func endLive(
        showing state: WorkoutActivityAttributes.ContentState, until dismissal: Date
    ) async {
        for activity in live {
            await activity.end(ActivityContent(state: state, staleDate: nil), dismissalPolicy: .after(dismissal))
        }
    }

    nonisolated private static func endAll() async {
        for activity in WorkoutActivity.activities { await activity.end(nil, dismissalPolicy: .immediate) }
    }

    nonisolated private static var live: [WorkoutActivity] {
        WorkoutActivity.activities.filter { $0.activityState == .active || $0.activityState == .stale }
    }
}
