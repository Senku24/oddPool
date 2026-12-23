import SwiftUI

/// The three native tabs from app.md §04 (Convert, Saved, Pace), with Settings as a sheet.
struct RootView: View {
    @Bindable var app: AppModel

    @State private var isShowingSettings = false
    @State private var shareRequest: SavedPlan?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        // A container that stays put while its content is swapped, so the cover has a stable host.
        ZStack {
            if app.isLoaded { tabs.accessibilityHidden(app.isShowingWalkthrough) } else { ScreenBackground() }
            if app.isShowingWalkthrough {
                WalkthroughScreen(offersFirstSet: app.convert.quick.isBlank, onClose: app.closeWalkthrough)
                    .transition(.opacity)
            }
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
        .sheet(isPresented: $isShowingSettings, onDismiss: app.showDueWalkthrough) { SettingsScreen(app: app) }
        .sheet(item: Binding(get: { app.pinDone }, set: { if $0 == nil { app.closePinDone() } })) { done in
            PinDoneSheet(done: done, onClose: app.closePinDone)
        }
        .deckCover(app: app, isActive: !app.isConvertSheetOpen)
        // After the sheets and the cover, so they follow it too.
        .environment(\.reducedEffects, app.preferences.reducesEffects)
        .environment(\.playsHaptics, app.preferences.playsHaptics)
        .onOpenURL { url in
            isShowingSettings = false
            Task { await app.open(url) }
        }
        .task {
            // Left over if the app was closed while sharing.
            ShareCardRenderer.cleanUp()
            await app.load()
        }
        .background { DraftAutosave(app: app) }
        // iOS only applies this while the app is in front.
        .onChange(of: app.deck.keepsScreenOn, initial: true) { _, isOn in
            UIApplication.shared.isIdleTimerDisabled = isOn
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { Task { await app.writeDraft() } }
        }
    }

    private var tabs: some View {
        TabView(selection: $app.selectedTab) {
            ConvertScreen(app: app, isShowingSettings: $isShowingSettings) {
                PoolsSheet(
                    app: app, selection: app.convert.pool, note: "pools.recompute", onPick: app.convert.update(pool:))
            } onShare: {
                shareRequest = $0
            }
            .shareFlow(request: $shareRequest)
            .tabItem { Label("tab.convert", systemImage: "arrow.left.arrow.right") }
            .tag(AppModel.Tab.convert)
            SavedScreen(app: app, isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.saved", systemImage: "bookmark") }
                .tag(AppModel.Tab.saved)
            PaceScreen(app: app, isShowingSettings: $isShowingSettings) { pool, onPick in
                PoolsSheet(app: app, selection: pool, note: "pools.paceOnly", onPick: onPick)
            }
            .tabItem { Label("tab.pace", systemImage: "stopwatch") }
            .tag(AppModel.Tab.pace)
        }
    }
}
