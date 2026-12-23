import SwiftUI

/// A small comic pill button with a full-size target: notice actions, the strategy chip.
struct ChipButtonStyle: ButtonStyle {
    var fill = Palette.surface

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .oddFont(.callout)
            .foregroundStyle(fill == Palette.surface ? Palette.text : Palette.onFill)
            .padding(.horizontal, Space.gutter)
            .frame(minHeight: Space.chipHeight)
            .comicSurface(fill: fill, isPressed: configuration.isPressed, cornerRadius: Space.chipHeight / 2)
            .frame(minHeight: Space.hit)
            .contentShape(.rect)
            .pressFeedback(isPressed: configuration.isPressed)
    }
}
