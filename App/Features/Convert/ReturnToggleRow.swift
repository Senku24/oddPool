import SwiftUI

/// "Always finish at the same wall": the one setting for how a set is fitted, as a card with a native switch.
struct ReturnToggleRow: View {
    let app: AppModel

    var body: some View {
        Toggle(
            "return.title",
            isOn: Binding(get: { app.convert.returnAfterEachRep }, set: { app.convert.setReturnAfterEachRep($0) })
        )
        .oddFont(.bodyStrong)
        .foregroundStyle(Palette.text)
        .tint(nil)  // The system's switch colour, not the app's Ink (design.md §2.5).
        .padding(.horizontal, Space.gutter)
        .frame(minHeight: Space.deckButton)
        .comicSurface()
        .sensoryFeedback(.selection, trigger: app.convert.returnAfterEachRep) { _, _ in app.preferences.playsHaptics }
    }
}
