import SwiftUI

/// The 56 pt comic button (design.md §5): Cap for the primary action, green to start a workout, surface for
/// secondary.
struct ComicButtonStyle: ButtonStyle {
    enum Kind {
        case primary, go, secondary
    }

    var kind: Kind = .primary

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(ComicLabelStyle())
            .oddFont(.bodyStrong)
            // Off, every kind sits on the plain surface, which is dark in dark mode.
            .foregroundStyle(kind == .secondary || !isEnabled ? Palette.text : Palette.onFill)
            .frame(maxWidth: .infinity, minHeight: Space.deckButton)
            .padding(.horizontal, Space.gutter)
            .contentShape(.rect)
            .comicSurface(fill: fill, isPressed: configuration.isPressed)
            .pressFeedback(isPressed: configuration.isPressed)
    }

    private var fill: Color {
        switch kind {
        case .primary: Palette.action
        case .go: Palette.go
        case .secondary: Palette.surface
        }
    }
}
