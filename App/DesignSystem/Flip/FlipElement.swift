import CoreGraphics

/// One filled and/or stroked shape in a Flip pose.
struct FlipElement: Sendable {
    enum Shape: Sendable {
        case path(String)
        case circle(x: CGFloat, y: CGFloat, radius: CGFloat)
        case ellipse(x: CGFloat, y: CGFloat, radiusX: CGFloat, radiusY: CGFloat)
        case roundedRect(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, radius: CGFloat)
    }

    let shape: Shape
    let fill: FlipInk?
    let stroke: FlipInk?
    let lineWidth: CGFloat
    let roundCap: Bool
}
