import SwiftUI

/// Lays a `LaneRoute` out in a rectangle: straight lengths from edge to edge, joined by half-circle
/// turns that bulge just past the edges (so the view insets this frame from the walls).
///
/// Gives the drawn path and the point and heading at any progress along it, for Flip during the
/// lane resolve animation. Geometry only uses floating point; distances stay in ticks.
struct LaneRouteGeometry {
    /// Which way Flip faces at a point on the route.
    enum Heading: Equatable {
        case right, left, turning
    }

    private enum Segment {
        case line(from: CGPoint, to: CGPoint)
        /// A half circle from the top to the bottom point; `bulgesRight` for a turn at the right edge.
        case turn(center: CGPoint, radius: CGFloat, bulgesRight: Bool)

        var length: CGFloat {
            switch self {
            case .line(let from, let to): abs(to.x - from.x)
            case .turn(_, let radius, _): .pi * radius
            }
        }

        func point(at fraction: CGFloat) -> CGPoint {
            switch self {
            case .line(let from, let to):
                return CGPoint(x: from.x + (to.x - from.x) * fraction, y: from.y)
            case .turn(let center, let radius, let bulgesRight):
                let angle = bulgesRight ? -.pi / 2 + .pi * fraction : -.pi / 2 - .pi * fraction
                return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
            }
        }
    }

    private let segments: [Segment]
    /// The last row when it stops mid-pool, for the ghost marker.
    let lastRowIfPartial: LaneRoute.Row?
    /// Arc length of the whole route, in points.
    let totalLength: CGFloat

    /// - Parameter frame: the rectangle the straight lengths span; rows are spread from its top to
    ///   its bottom (one row sits in the middle).
    init(route: LaneRoute, in frame: CGRect) {
        let rows = route.rows
        let ys: [CGFloat] =
            rows.count == 1
            ? [frame.midY]
            : rows.indices.map { frame.minY + frame.height * CGFloat($0) / CGFloat(rows.count - 1) }
        var segments: [Segment] = []
        for (index, row) in rows.enumerated() {
            let startX = row.towardFar ? frame.minX : frame.maxX
            let endX: CGFloat
            switch row.extent {
            case .full:
                endX = row.towardFar ? frame.maxX : frame.minX
            case .partial(let numerator, let denominator):
                let fraction = CGFloat(numerator) / CGFloat(max(denominator, 1))
                endX = row.towardFar ? frame.minX + frame.width * fraction : frame.maxX - frame.width * fraction
            }
            segments.append(.line(from: CGPoint(x: startX, y: ys[index]), to: CGPoint(x: endX, y: ys[index])))
            if index < rows.count - 1 {
                let radius = (ys[index + 1] - ys[index]) / 2
                let center = CGPoint(x: endX, y: ys[index] + radius)
                segments.append(.turn(center: center, radius: radius, bulgesRight: row.towardFar))
            }
        }
        self.segments = segments
        if let last = rows.last, case .partial = last.extent { lastRowIfPartial = last } else { lastRowIfPartial = nil }
        totalLength = segments.reduce(0) { $0 + $1.length }
    }

    /// The route as a stroke path.
    var path: Path {
        var path = Path()
        for segment in segments {
            switch segment {
            case .line(let from, let to):
                if path.isEmpty { path.move(to: from) }
                path.addLine(to: to)
            case .turn(let center, let radius, let bulgesRight):
                path.addArc(
                    center: center, radius: radius, startAngle: .degrees(-90),
                    endAngle: .degrees(bulgesRight ? 90 : -270), clockwise: !bulgesRight)
            }
        }
        return path
    }

    /// The point at `progress` (0 = start, 1 = finish), clamped to the route.
    func point(at progress: CGFloat) -> CGPoint {
        let (segment, fraction) = locate(progress)
        return segment.point(at: fraction)
    }

    /// Which way the swimmer faces at `progress`.
    func heading(at progress: CGFloat) -> Heading {
        let (segment, _) = locate(progress)
        switch segment {
        case .line(let from, let to): return to.x >= from.x ? .right : .left
        case .turn: return .turning
        }
    }

    private func locate(_ progress: CGFloat) -> (Segment, CGFloat) {
        guard let first = segments.first, let last = segments.last else {
            return (.line(from: .zero, to: .zero), 0)
        }
        let clamped = min(max(progress, 0), 1)
        if clamped == 0 { return (first, 0) }
        var remaining = clamped * totalLength
        for segment in segments {
            if remaining <= segment.length, segment.length > 0 {
                return (segment, remaining / segment.length)
            }
            remaining -= segment.length
        }
        return (last, 1)
    }
}
