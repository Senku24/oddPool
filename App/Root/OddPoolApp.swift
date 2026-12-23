import AppIntents
import OddPoolCore
import SwiftUI
import WidgetKit

/// App entry point: builds the shared model with its real store, haptics and Live Activity.
@main
struct OddPoolApp: App {
    @State private var app: AppModel?

    init() {
        let app = Self.makeModel()
        _app = State(initialValue: app)
        // Before any scene exists: the Lock Screen button can launch the app in the background.
        AppDependencyManager.shared.add(
            dependency: NextSetAction { workoutId, setNumber in await app?.finishSet(setNumber, of: workoutId) })
    }

    var body: some Scene {
        WindowGroup {
            if let app {
                RootView(app: app)
            } else {
                // Only reachable if the blank draft's literals left InputLimits; every test builds it.
                ContentUnavailableView("error.start", systemImage: "exclamationmark.triangle")
            }
        }
    }

    private static func makeModel() -> AppModel? {
        guard let draft = try? ConvertDraft.blank() else { return nil }
        let storage = LaunchStorage.current
        let store = LibraryStore(directory: storage.directory)
        let preferences = PreferencesModel(defaults: storage.defaults)
        let haptics = SystemHaptics(isEnabled: { preferences.playsHaptics })
        let rating = RatingPrompt(defaults: storage.defaults, version: AppVersion.current)
        let deck = DeckModel(
            store: store, haptics: haptics, activityHost: WorkoutActivityHost(),
            preferences: { preferences.activity }, onFinish: { rating.workoutFinished(at: Date()) })
        let widget = WidgetSnapshotWriter(file: storage.widgetFile) {
            WidgetCenter.shared.reloadTimelines(ofKind: WidgetSnapshotFile.widgetKind)
        }
        return AppModel(
            draft: draft, store: store, haptics: haptics, deck: deck, widget: WidgetModel(writer: widget),
            hints: HintCoordinator(defaults: storage.defaults), preferences: preferences, rating: rating)
    }
}
