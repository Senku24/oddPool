import Foundation

@testable import OddPool

/// An app model with fakes for everything outside it, already loaded.
@MainActor
enum AppFixtures {
    static func model(
        store: FakeStore = FakeStore(), widget: FakeWidgetWriter = FakeWidgetWriter(),
        haptics: any Haptics = SilentHaptics(), host: FakeActivityHost = FakeActivityHost(),
        defaults: UserDefaults = HintFixtures.defaults()
    ) async throws -> AppModel {
        let preferences = PreferencesModel(defaults: defaults)
        let deck = DeckModel(
            store: store, haptics: haptics, activityHost: host, preferences: { preferences.activity })
        let app = AppModel(
            draft: try .sample(), store: store, haptics: haptics, deck: deck, widget: WidgetModel(writer: widget),
            hints: HintCoordinator(defaults: defaults), preferences: preferences,
            rating: RatingPrompt(defaults: defaults, version: "1.0.1"),
            now: { Date(timeIntervalSince1970: 1_700_000_000) })
        await app.load()
        await app.finishWriting()
        return app
    }
}

struct SilentHaptics: Haptics {
    func success() {}
}
