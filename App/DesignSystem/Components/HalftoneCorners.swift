import SwiftUI

/// Water halftone dot bursts at two opposite canvas corners (design.md §4). Never behind numbers:
/// callers place it as the screen background. Off with Increase Contrast and Reduced effects.
struct HalftoneCorners: View {
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.reducedEffects) private var reducedEffects

    private static let spacing: CGFloat = 14
    private static let maximumDotRadius: CGFloat = 4
    private static let reach: CGFloat = 170

    var body: some View {
        if contrast == .increased || reducedEffects {
            Color.clear
        } else {
            Canvas { context, size in
                draw(in: &context, from: CGPoint(x: size.width, y: 0), size: size)
                draw(in: &context, from: CGPoint(x: 0, y: size.height), size: size)
            }
            .accessibilityHidden(true)
            .allowsHitTesting(false)
        }
    }

    /// Dots shrink with distance from `corner` and vanish at `reach`.
    private func draw(in context: inout GraphicsContext, from corner: CGPoint, size: CGSize) {
        let steps = Int(Self.reach / Self.spacing)
        for column in 0...steps {
            for row in 0...steps {
                let x = corner.x == 0 ? CGFloat(column) * Self.spacing : size.width - CGFloat(column) * Self.spacing
                let y = corner.y == 0 ? CGFloat(row) * Self.spacing : size.height - CGFloat(row) * Self.spacing
                let distance = hypot(x - corner.x, y - corner.y)
                let radius = Self.maximumDotRadius * max(0, 1 - distance / Self.reach)
                guard radius > 0.4 else { continue }
                let dot = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: dot), with: .color(Palette.halftone))
            }
        }
    }
}
