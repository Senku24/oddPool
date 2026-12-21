@testable import OddPool

/// Records what the Live Activity would show.
@MainActor
final class FakeActivityHost: WorkoutActivityHosting {
    enum Event: Equatable {
        case show(set: Int?)
        case finish, clear
    }

    var running: RunningWorkoutActivity?
    private(set) var events: [Event] = []
    private(set) var attributes: WorkoutActivityAttributes?
    private(set) var state: WorkoutActivityAttributes.ContentState?

    func show(_ attributes: WorkoutActivityAttributes, _ state: WorkoutActivityAttributes.ContentState) {
        self.attributes = attributes
        self.state = state
        events.append(.show(set: state.current?.number))
    }

    func finish(_ state: WorkoutActivityAttributes.ContentState) {
        self.state = state
        events.append(.finish)
    }

    func clear() { events.append(.clear) }
}
