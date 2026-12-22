import SwiftUI

/// A tappable comic panel (strategy panels, the other-strategy tile, Open deck): presses like a button.
struct PanelButtonStyle: ButtonStyle {
    var isSelected = false
    /// Replaces the plain or selected fill; its text is always Ink.
    var fill: Color?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isSelected || fill != nil ? Palette.onFill : Palette.text)
            .contentShape(.rect)
            .comicSurface(
                fill: fill ?? (isSelected ? Palette.selected : Palette.surface), isPressed: configuration.isPressed)
    }
}
