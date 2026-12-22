import SwiftUI

/// The 56 pt comic button (design.md §5): Cap for the primary action, green to open Deck, surface for
/// secondary.
struct ComicButtonStyle: ButtonStyle {
    enum Kind {
        case primary, go, secondary
    }

    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .oddFont(.bodyStrong)
            .foregroundStyle(kind == .secondary ? Palette.text : Palette.onFill)
            .frame(maxWidth: .infinity, minHeight: Space.deckButton)
            .padding(.horizontal, Space.margin)
            .contentShape(.rect)
            .comicSurface(fill: fill, isPressed: configuration.isPressed)
    }

    private var fill: Color {
        switch kind {
        case .primary: Palette.action
        case .go: Palette.go
        case .secondary: Palette.surface
        }
    }
}
