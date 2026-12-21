import SwiftUI

/// Stand-in for the Settings sheet until P8-02.
struct SettingsPlaceholderView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ContentUnavailableView("settings.title", systemImage: "gearshape", description: Text("placeholder.body"))
                .navigationTitle("settings.title")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("action.done") { dismiss() }
                    }
                }
        }
    }
}
