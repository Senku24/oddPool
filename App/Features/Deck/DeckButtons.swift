import SwiftUI

/// Previous set and Next set (Done on the last one), 56 pt, always on screen.
struct DeckButtons: View {
    let deck: DeckModel
    let session: DeckSession

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Space.gutter) {
                previous.fixedSize(horizontal: true, vertical: false)
                next
            }
            VStack(spacing: Space.gutter) {
                next
                previous
            }
        }
    }

    private var previous: some View {
        Button(dynamicTypeSize.isAccessibilitySize ? "deck.back.short" : "deck.back", action: deck.previous)
            .buttonStyle(ComicButtonStyle(kind: .secondary))
            .disabled(session.index == 0)
            .accessibilityLabel(Text("deck.back"))
    }

    private var next: some View {
        Button(session.isLast ? "action.done" : "deck.nextSet", action: deck.next)
            .buttonStyle(ComicButtonStyle())
    }
}
