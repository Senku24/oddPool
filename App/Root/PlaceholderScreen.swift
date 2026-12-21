import SwiftUI

/// Stand-in for a tab until its feature is built (Phases 4–8). Removed feature by feature.
struct PlaceholderScreen: View {
    let title: LocalizedStringKey
    @Binding var isShowingSettings: Bool

    var body: some View {
        NavigationStack {
            ContentUnavailableView(title, systemImage: "hammer", description: Text("placeholder.body"))
                .navigationTitle(title)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            isShowingSettings = true
                        } label: {
                            Label("settings.title", systemImage: "gearshape")
                        }
                    }
                }
        }
    }
}
