import AppIntents
import Foundation

/// The Live Activity's one button: "Next set", or "Done" on the last set. Runs in the app's process,
/// so the app stays the only writer (ADR 0004).
///
/// It names the set it was drawn for. A second tap on a view that has not updated yet does nothing
/// instead of skipping a set.
struct NextSetIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "live.button.next"
    static let isDiscoverable = false

    @Parameter(title: "live.intent.workout") var workoutId: String
    @Parameter(title: "live.intent.set") var setNumber: Int
    @Dependency private var action: NextSetAction

    init() {}

    init(workoutId: UUID, setNumber: Int) {
        self.workoutId = workoutId.uuidString
        self.setNumber = setNumber
    }

    func perform() async throws -> some IntentResult {
        if let id = UUID(uuidString: workoutId) { await action.perform(id, setNumber) }
        return .result()
    }
}
