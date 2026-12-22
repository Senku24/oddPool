import SwiftUI

/// Opens what Convert shows in Deck. Green, like every button that opens Deck. No save needed (app.md §03).
struct OpenDeckRow: View {
    let app: AppModel
    let text: DistanceText

    var body: some View {
        if app.canSave {
            Button {
                app.openShownWorkout(text: text)
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("saved.openDeck").oddFont(.bodyStrong)
                        if app.currentPlan == nil {
                            Text("deck.noSave").oddFont(.caption)
                        }
                    }
                    Spacer(minLength: Space.rhythm)
                    Image(systemName: "arrow.right").oddFont(.bodyStrong).accessibilityHidden(true)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Space.gutter)
                .padding(.vertical, Space.rhythm)
                .frame(maxWidth: .infinity, minHeight: Space.deckButton)
            }
            .buttonStyle(PanelButtonStyle(fill: Palette.go))
        }
    }
}
