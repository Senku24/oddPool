import SwiftUI

/// The three native tabs from app.md §04 (Convert, Saved, Pace), with Settings as a sheet.
struct RootView: View {
    @Bindable var app: AppModel

    @State private var isShowingSettings = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        // Read in `body` so this view observes it directly.
        let session = app.deck.session
        // A container that stays put while its content is swapped, so the cover has a stable host.
        ZStack {
            if app.isLoaded { tabs } else { ScreenBackground() }
        }
        .tint(Palette.text)
        .overlay {
            if let stamp = app.stamp {
                StampView(
                    text: String(localized: stamp == .saved ? "saved.stamp" : "pin.stamp"), onFinished: app.clearStamp
                )
                .id(stamp)
            }
        }
        .sheet(isPresented: $isShowingSettings) { SettingsPlaceholderView() }
        // Constant: Deck closes only through its own buttons.
        .fullScreenCover(item: .constant(session)) { DeckScreen(app: app, session: $0) }
        .onOpenURL { url in
            guard let link = WorkoutLink(url) else { return }
            isShowingSettings = false
            Task { await app.open(link) }
        }
        .task {
            // Left over if the app was closed while sharing.
            ShareCardRenderer.cleanUp()
            await app.load()
        }
        .background { DraftAutosave(app: app) }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { Task { await app.writeDraft() } }
        }
    }

    private var tabs: some View {
        TabView(selection: $app.selectedTab) {
            ConvertScreen(app: app, isShowingSettings: $isShowingSettings) { PoolsSheet(app: app) }
                .tabItem { Label("tab.convert", systemImage: "arrow.left.arrow.right") }
                .tag(AppModel.Tab.convert)
            SavedScreen(app: app, isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.saved", systemImage: "bookmark") }
                .tag(AppModel.Tab.saved)
            PlaceholderScreen(title: "tab.pace", isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.pace", systemImage: "stopwatch") }
                .tag(AppModel.Tab.pace)
        }
    }
}
