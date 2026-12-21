import OddPoolCore
import SwiftUI

/// App entry point: builds the shared model with its real store and haptics.
@main
struct OddPoolApp: App {
    @State private var app = Self.makeModel()

    var body: some Scene {
        WindowGroup {
            if let app {
                RootView(app: app)
            } else {
                // Only reachable if the sample's literals left InputLimits; tests guard against it.
                ContentUnavailableView("error.sample", systemImage: "exclamationmark.triangle")
            }
        }
    }

    private static func makeModel() -> AppModel? {
        guard let draft = try? ConvertDraft.sample() else { return nil }
        return AppModel(
            draft: draft, store: LibraryStore(directory: LibraryStore.defaultDirectory),
            haptics: SystemHaptics(isEnabled: { true }))
    }
}
