import SwiftUI

/// Tells the app model when the Convert draft changes, so it can be saved.
///
/// A view of its own because it reads the whole draft: in `RootView`, every edit would redraw all tabs.
struct DraftAutosave: View {
    let app: AppModel

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .onChange(of: app.convert.draft) { app.draftChanged() }
    }
}
