import SwiftUI

/// A tappable comic panel (strategy panels, workout rows, saved plans): presses like a button.
struct PanelButtonStyle: ButtonStyle {
    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isSelected ? Palette.onFill : Palette.text)
            .contentShape(.rect)
            .comicSurface(fill: isSelected ? Palette.selected : Palette.surface, isPressed: configuration.isPressed)
            .pressFeedback(isPressed: configuration.isPressed)
    }
}
