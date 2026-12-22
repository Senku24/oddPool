import SwiftUI

/// Where the ruler's parts sit, and how they are drawn. Colours follow the lane art.
struct RulerLayout {
    static let flipSize: CGFloat = 34
    private static let ropeY: CGFloat = 38
    private static let baseSpacing: CGFloat = 13
    private static let floatRadius: CGFloat = 2.6
    private static let labelledRadius: CGFloat = 4.5
    private static let currentRadius: CGFloat = 7
    private static let wallSize = CGSize(width: 8, height: 26)
    private static let labelGap: CGFloat = 9
    /// The number above the ruler grows with the text size, so the small labels need not grow as far.
    private static let maximumTextScale: CGFloat = 1.5

    private let textScale: CGFloat

    init(textScale: CGFloat) { self.textScale = min(max(textScale, 1), Self.maximumTextScale) }

    private var labelHeight: CGFloat { OddFont.caption.size * textScale }
    /// Between two floats.
    var spacing: CGFloat { Self.baseSpacing * textScale }
    var height: CGFloat { Self.ropeY + Self.labelGap + labelHeight + Space.rhythm }

    /// Draws the floats that fit, with `position` (in steps) in the middle.
    ///
    /// - Parameter isSet: false while the field is blank; the middle float is then not filled in.
    func draw(
        _ scale: NumberScale, at position: CGFloat, isSet: Bool, locale: Locale, in context: inout GraphicsContext,
        size: CGSize
    ) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.selected))
        let middle = size.width / 2
        let x = { (index: Int) in middle + (CGFloat(index) - position) * spacing }
        let reach = middle / spacing + 3
        let lower = max(Int(clampedIndex(position - reach)), 0)
        let upper = min(Int(clampedIndex(position + reach)), scale.count - 1)
        drawRope(from: x(-1), to: x(scale.count), in: &context, size: size)
        if lower <= upper {
            for index in lower...upper {
                let isLabelled = scale.hasLabel(at: index)
                drawFloat(
                    at: x(index), radius: isLabelled ? Self.labelledRadius : Self.floatRadius,
                    fill: Palette.Brand.paper, in: &context)
                if isLabelled {
                    drawLabel(scale.text(for: scale.value(at: index), locale: locale), at: x(index), in: &context)
                }
            }
        }
        let fill = isSet ? Palette.Brand.cap : Palette.Brand.paper
        drawFloat(at: middle, radius: Self.currentRadius, fill: fill, in: &context)
    }

    /// Keeps a typed value far off the ruler from overflowing `Int`.
    private func clampedIndex(_ position: CGFloat) -> CGFloat { min(max(position, -1), 1_000_000) }

    private func drawRope(from start: CGFloat, to end: CGFloat, in context: inout GraphicsContext, size: CGSize) {
        var rope = Path()
        rope.move(to: CGPoint(x: max(start, 0), y: Self.ropeY))
        rope.addLine(to: CGPoint(x: min(max(end, 0), size.width), y: Self.ropeY))
        context.stroke(rope, with: .color(Palette.Brand.ink), lineWidth: Space.outlineThin)
        for x in [start, end] where (-Self.wallSize.width...size.width + Self.wallSize.width).contains(x) {
            let wall = CGRect(
                x: x - Self.wallSize.width / 2, y: Self.ropeY - Self.wallSize.height / 2, width: Self.wallSize.width,
                height: Self.wallSize.height)
            context.fill(
                Path(roundedRect: wall, cornerRadius: Self.wallSize.width / 2, style: .continuous),
                with: .color(Palette.Brand.ink))
        }
    }

    private func drawFloat(at x: CGFloat, radius: CGFloat, fill: Color, in context: inout GraphicsContext) {
        let circle = Path(
            ellipseIn: CGRect(x: x - radius, y: Self.ropeY - radius, width: radius * 2, height: radius * 2))
        context.fill(circle, with: .color(fill))
        context.stroke(circle, with: .color(Palette.Brand.ink), lineWidth: Space.outlineThin)
    }

    private func drawLabel(_ text: String, at x: CGFloat, in context: inout GraphicsContext) {
        let label = Text(text)
            .font(.system(size: labelHeight, weight: OddFont.caption.weight, design: .rounded))
            .foregroundStyle(Palette.onFill)
        context.draw(label, at: CGPoint(x: x, y: Self.ropeY + Self.labelGap), anchor: .top)
    }
}
