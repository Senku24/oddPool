import SwiftUI

/// Turns `FlipElement` shapes into SwiftUI paths in the art's local coordinates.
enum FlipShapeBuilder {
    /// Every pose's outlines, read once: Flip is redrawn on each frame while he swims.
    private static let paths: [FlipPose: [Path]] = Dictionary(
        uniqueKeysWithValues: FlipPose.allCases.map { pose in (pose, pose.art.elements.map { path(for: $0.shape) }) })

    /// One outline per element of the pose's art, in the same order.
    static func paths(for pose: FlipPose) -> [Path] { paths[pose] ?? [] }

    /// The element's outline; empty if its path data cannot be read (a generator bug the
    /// `SVGPathParserTests` catch).
    static func path(for shape: FlipElement.Shape) -> Path {
        switch shape {
        case .circle(let x, let y, let radius):
            return Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
        case .ellipse(let x, let y, let radiusX, let radiusY):
            return Path(ellipseIn: CGRect(x: x - radiusX, y: y - radiusY, width: radiusX * 2, height: radiusY * 2))
        case .roundedRect(let x, let y, let width, let height, let radius):
            return Path(
                roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerRadius: radius,
                style: .continuous)
        case .path(let data):
            guard let commands = try? SVGPathParser.commands(in: data) else { return Path() }
            var path = Path()
            for command in commands {
                switch command {
                case .move(let point): path.move(to: point)
                case .line(let point): path.addLine(to: point)
                case .curve(let to, let control1, let control2):
                    path.addCurve(to: to, control1: control1, control2: control2)
                case .quadCurve(let to, let control): path.addQuadCurve(to: to, control: control)
                case .close: path.closeSubpath()
                }
            }
            return path
        }
    }
}
