import SwiftUI

/// Start workout when it was only opened; then Previous and Next (Finish workout on the last one). 56 pt, always on screen.
struct DeckButtons: View {
    let deck: DeckModel
    let session: DeckSession

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Space.gutter) {
                if session.isStarted { previous.fixedSize(horizontal: true, vertical: false) }
                forward
            }
            VStack(spacing: Space.gutter) {
                forward
                if session.isStarted { previous }
            }
        }
    }

    private var previous: some View {
        Button(dynamicTypeSize.isAccessibilitySize ? "deck.back.short" : "deck.back", action: deck.previous)
            .buttonStyle(ComicButtonStyle(kind: .secondary))
            .disabled(session.index == 0)
            .accessibilityLabel(Text("deck.back"))
    }

    /// One button throughout, so VoiceOver's focus stays on it when it changes.
    private var forward: some View {
        Button(forwardTitle) { if session.isStarted { deck.next() } else { deck.start() } }
            .buttonStyle(ComicButtonStyle(kind: session.isStarted ? .primary : .go))
    }

    private var forwardTitle: LocalizedStringKey {
        guard session.isStarted else { return "deck.start" }
        return session.isLast ? "deck.finish" : "deck.nextSet"
    }
}
