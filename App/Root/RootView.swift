import SwiftUI

/// The three native tabs from app.md §04 (Convert, Saved, Pace), with Settings as a sheet.
struct RootView: View {
    @State private var isShowingSettings = false
    @State private var quickModel = try? QuickConvertModel.sample()

    var body: some View {
        TabView {
            convertTab
                .tabItem { Label("tab.convert", systemImage: "arrow.left.arrow.right") }
            PlaceholderScreen(title: "tab.saved", isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.saved", systemImage: "bookmark") }
            PlaceholderScreen(title: "tab.pace", isShowingSettings: $isShowingSettings)
                .tabItem { Label("tab.pace", systemImage: "stopwatch") }
        }
        .tint(Palette.text)
        .sheet(isPresented: $isShowingSettings) {
            SettingsPlaceholderView()
        }
    }

    @ViewBuilder private var convertTab: some View {
        if let quickModel {
            ConvertScreen(model: quickModel, isShowingSettings: $isShowingSettings)
        } else {
            // Only reachable if the sample's literals left InputLimits; tests guard against it.
            ContentUnavailableView("error.sample", systemImage: "exclamationmark.triangle")
        }
    }
}

#Preview {
    RootView()
}
