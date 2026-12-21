import SwiftUI

/// One pose of Flip as drawing data, generated from `design/flip/` by `scripts/gen-flip.py`.
///
/// Coordinates are the SVG's local space: the body is centred on (61, 62) and the art fits a
/// 144-unit square (the 240 pt artboard divided by its 1.667 scale).
struct FlipArt: Sendable {
    /// Side of the square the art is designed in.
    static let canvasSize: CGFloat = 144
    /// The body centre the pose's rotation and squash pivot around.
    static let pivot = CGPoint(x: 61, y: 62)

    let rotationDegrees: Double
    let scaleX: CGFloat
    let scaleY: CGFloat
    let elements: [FlipElement]
}
