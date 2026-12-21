import SwiftUI

/// The 56 pt comic button (design.md §5): Cap for the primary action, surface for secondary.
struct ComicButtonStyle: ButtonStyle {
    enum Kind {
        case primary, secondary
    }

    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .oddFont(.bodyStrong)
            .foregroundStyle(kind == .primary ? Palette.onFill : Palette.text)
            .frame(maxWidth: .infinity, minHeight: Space.deckButton)
            .padding(.horizontal, Space.margin)
            .contentShape(.rect)
            .comicSurface(fill: kind == .primary ? Palette.action : Palette.surface, isPressed: configuration.isPressed)
    }
}
