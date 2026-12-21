import SwiftUI

/// Flip's goggles, OddPool's mark where there is no room for Flip.
struct GogglesMark: View {
    var width: CGFloat = 26

    /// Height and line as parts of the width.
    private static let height: CGFloat = 12 / 26
    private static let line: CGFloat = 2.4 / 26

    var body: some View {
        GogglesShape()
            .stroke(style: StrokeStyle(lineWidth: width * Self.line, lineCap: .round))
            .frame(width: width, height: width * Self.height)
            .accessibilityHidden(true)
    }
}

private struct GogglesShape: Shape {
    func path(in rect: CGRect) -> Path {
        let lens = rect.height * 0.8
        let gap = lens * 0.25
        var path = Path()
        for x in [rect.midX - gap / 2 - lens, rect.midX + gap / 2] {
            path.addEllipse(in: CGRect(x: x, y: rect.midY - lens / 2, width: lens, height: lens))
        }
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX - gap / 2 - lens, y: rect.midY))
        path.move(to: CGPoint(x: rect.midX + gap / 2 + lens, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}
