import SwiftUI

/// The comic surface every panel, button and card shares (design.md §4–§5): a fill, an Ink outline
/// with continuous corners and a hard offset shadow with no blur.
///
/// Pressed surfaces sink into their shadow; with Reduce Motion or Reduced effects the outline
/// thickens instead. Increase Contrast thickens every outline.
struct ComicSurface: ViewModifier {
    var fill: Color = Palette.surface
    var isPressed = false
    var cornerRadius: CGFloat = Space.corner

    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        let sinks = isPressed && !policy.usesFallbacks
        content
            .background(isEnabled ? fill : Palette.surface, in: shape)
            .overlay { shape.strokeBorder(outlineColor, lineWidth: outlineWidth(policy: policy)) }
            .background {
                shape.fill(isEnabled ? Palette.shadow : Palette.textSecondary)
                    .offset(x: shadowOffset(sinks: sinks), y: shadowOffset(sinks: sinks))
            }
            .offset(x: sinks ? Space.pressDepth : 0, y: sinks ? Space.pressDepth : 0)
            .opacity(isEnabled ? 1 : Space.disabledOpacity)
            .animation(policy.animation(Motion.press), value: isPressed)
    }

    private var outlineColor: Color { isEnabled ? Palette.outline : Palette.textSecondary }

    private func outlineWidth(policy: MotionPolicy) -> CGFloat {
        if isPressed && policy.usesFallbacks { return Space.outlinePressed }
        return contrast == .increased ? Space.outlineHighContrast : Space.outline
    }

    private func shadowOffset(sinks: Bool) -> CGFloat {
        sinks ? Space.shadow - Space.pressDepth : Space.shadow
    }
}

extension View {
    /// Draws this view on a comic surface.
    func comicSurface(fill: Color = Palette.surface, isPressed: Bool = false, cornerRadius: CGFloat = Space.corner)
        -> some View
    {
        modifier(ComicSurface(fill: fill, isPressed: isPressed, cornerRadius: cornerRadius))
    }
}
