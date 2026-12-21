import SwiftUI

/// Flip, drawn from the generated pose data. Decorative: hidden from VoiceOver and excluded from
/// Smart Invert (design.md §12.1). Text equivalents live on the surrounding view.
struct FlipView: View {
    let pose: FlipPose
    /// Mirrors the art horizontally; the source art faces right.
    var facesLeft = false

    var body: some View {
        Canvas { context, size in
            let art = pose.art
            let scale = min(size.width, size.height) / FlipArt.canvasSize
            context.translateBy(x: size.width / 2, y: size.height / 2)
            context.scaleBy(x: facesLeft ? -scale : scale, y: scale)
            context.rotate(by: .degrees(art.rotationDegrees))
            context.scaleBy(x: art.scaleX, y: art.scaleY)
            context.translateBy(x: -FlipArt.pivot.x, y: -FlipArt.pivot.y)
            for element in art.elements {
                let path = FlipShapeBuilder.path(for: element.shape)
                if let fill = element.fill { context.fill(path, with: .color(fill.color)) }
                if let stroke = element.stroke, element.lineWidth > 0 {
                    let cap: CGLineCap = element.roundCap ? .round : .butt
                    context.stroke(
                        path, with: .color(stroke.color),
                        style: StrokeStyle(lineWidth: element.lineWidth, lineCap: cap, lineJoin: .round))
                }
            }
        }
        .accessibilityHidden(true)
        .accessibilityIgnoresInvertColors()
    }
}

#Preview("Poses") {
    HStack {
        ForEach(FlipPose.allCases, id: \.self) { pose in
            FlipView(pose: pose).frame(width: 64, height: 64)
        }
    }
    .padding()
}
