import SwiftUI

/// The three native tabs from app.md §04 (Convert, Saved, Pace), with Settings as a sheet.
struct RootView: View {
    @State private var isShowingSettings = false

    var body: some View {
        TabView {
            PlaceholderScreen(title: "tab.convert", isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.convert", systemImage: "arrow.left.arrow.right") }
            PlaceholderScreen(title: "tab.saved", isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.saved", systemImage: "bookmark") }
            PlaceholderScreen(title: "tab.pace", isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.pace", systemImage: "stopwatch") }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsPlaceholderView()
        }
    }
}

#Preview {
    RootView()
}
