import SwiftUI

/// Water halftone dot bursts at canvas corners (design.md §4). Never behind numbers: callers place it
/// as the background. Off with Increase Contrast and Reduced effects.
struct HalftoneCorners: View {
    enum Style {
        /// Two opposite corners of a whole screen.
        case screen
        /// One small burst at the top trailing corner of the widget.
        case widget
        /// The top trailing corner of a screen, for the strip behind its top controls.
        case topBar
    }

    var style = Style.screen

    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        if contrast == .increased || reducedEffects {
            Color.clear
        } else {
            Canvas { context, size in
                draw(in: &context, from: CGPoint(x: size.width, y: 0), size: size)
                if style == .screen { draw(in: &context, from: CGPoint(x: 0, y: size.height), size: size) }
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)
        }
    }

    private var spacing: CGFloat { style == .widget ? 8 : 14 }
    private var maximumDotRadius: CGFloat { style == .widget ? 2.8 : 4 }
    private var reach: CGFloat { style == .widget ? 84 : 170 }

    /// Dots shrink with distance from `corner` and vanish at `reach`.
    private func draw(in context: inout GraphicsContext, from corner: CGPoint, size: CGSize) {
        let steps = Int(reach / spacing)
        for column in 0...steps {
            for row in 0...steps {
                let x = corner.x == 0 ? CGFloat(column) * spacing : size.width - CGFloat(column) * spacing
                let y = corner.y == 0 ? CGFloat(row) * spacing : size.height - CGFloat(row) * spacing
                let radius = maximumDotRadius * max(0, 1 - hypot(x - corner.x, y - corner.y) / reach)
                guard radius > 0.4 else { continue }
                let dot = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: dot), with: .color(Palette.halftone))
            }
        }
    }
}
