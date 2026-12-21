import SwiftUI

/// Where the lane's parts sit inside the drawing (design/screens/convert, prototype lane art).
struct LaneLayout {
    static let height: CGFloat = 128
    static let routeWidth: CGFloat = 3
    static let flipSize: CGFloat = 40
    static let flipLift: CGFloat = 3
    private static let wallWidth: CGFloat = 10
    private static let wallInset: CGFloat = 26
    private static let routeInset: CGFloat = 30
    private static let ropeDotRadius: CGFloat = 2.6
    private static let ropeDotStroke: CGFloat = 1.3
    private static let ropeDotCount = 14
    private static let topRopeY: CGFloat = 10
    private static let routeTop: CGFloat = 28
    private static let routeBottom: CGFloat = 80
    private static let bottomRopeY: CGFloat = 96
    private static let labelBaseline: CGFloat = 116

    let size: CGSize
    let startWall: CGRect
    let farWall: CGRect
    let routeFrame: CGRect

    init(size: CGSize, route: LaneRoute) {
        self.size = size
        let wallHeight = Self.bottomRopeY - Self.topRopeY + Self.wallWidth
        startWall = CGRect(
            x: Self.wallInset, y: Self.topRopeY - Self.wallWidth / 2, width: Self.wallWidth, height: wallHeight)
        farWall = CGRect(
            x: size.width - Self.wallInset - Self.wallWidth, y: startWall.minY, width: Self.wallWidth,
            height: wallHeight)
        routeFrame = CGRect(
            x: startWall.maxX + Self.routeInset, y: Self.routeTop,
            width: max(farWall.minX - startWall.maxX - Self.routeInset * 2, 1), height: Self.routeBottom - Self.routeTop
        )
    }

    var labelY: CGFloat { Self.labelBaseline }

    /// Between the first two rows, where the middle lengths are left out.
    var countPillY: CGFloat { routeFrame.minY + routeFrame.height / 4 }

    /// X of the ghost marker for a mid-pool route.
    func ghostX(route: LaneRoute) -> CGFloat? {
        guard route.finish == .midPool, let row = route.rows.last,
            case .partial(let numerator, let denominator) = row.extent
        else { return nil }
        let fraction = CGFloat(numerator) / CGFloat(max(denominator, 1))
        return row.towardFar
            ? routeFrame.minX + routeFrame.width * fraction : routeFrame.maxX - routeFrame.width * fraction
    }

    func drawRopes(in context: inout GraphicsContext) {
        let span = farWall.minX - startWall.maxX
        for y in [Self.topRopeY, Self.bottomRopeY] {
            for index in 0..<Self.ropeDotCount {
                let x = startWall.maxX + span * (CGFloat(index) + 0.5) / CGFloat(Self.ropeDotCount)
                let dot = Path(
                    ellipseIn: CGRect(
                        x: x - Self.ropeDotRadius, y: y - Self.ropeDotRadius, width: Self.ropeDotRadius * 2,
                        height: Self.ropeDotRadius * 2))
                context.fill(dot, with: .color(Palette.Brand.paper))
                context.stroke(dot, with: .color(Palette.Brand.ink), lineWidth: Self.ropeDotStroke)
            }
        }
    }

    func drawWalls(in context: inout GraphicsContext) {
        for wall in [startWall, farWall] {
            context.fill(
                Path(roundedRect: wall, cornerRadius: Self.wallWidth / 2, style: .continuous),
                with: .color(Palette.Brand.ink))
        }
    }

    /// The unswum rest of the last length (dotted) and a dashed marker line at the stop.
    func drawGhost(in context: inout GraphicsContext, geometry: LaneRouteGeometry) {
        guard let row = geometry.lastRowIfPartial, let x = ghostXPoint(geometry: geometry) else { return }
        let end = geometry.point(at: 1)
        var rest = Path()
        rest.move(to: CGPoint(x: x.x + (row.towardFar ? Self.routeInset / 2 : -Self.routeInset / 2), y: end.y))
        rest.addLine(to: CGPoint(x: row.towardFar ? routeFrame.maxX : routeFrame.minX, y: end.y))
        context.stroke(
            rest, with: .color(Palette.Brand.ink),
            style: StrokeStyle(lineWidth: Self.routeWidth, lineCap: .round, dash: [2, 7]))
        var markerLine = Path()
        markerLine.move(to: CGPoint(x: x.x, y: Self.topRopeY + Self.wallWidth))
        markerLine.addLine(to: CGPoint(x: x.x, y: Self.bottomRopeY - Self.wallWidth / 2))
        context.stroke(markerLine, with: .color(Palette.Brand.ink), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
    }

    private func ghostXPoint(geometry: LaneRouteGeometry) -> CGPoint? {
        geometry.lastRowIfPartial == nil ? nil : geometry.point(at: 1)
    }
}
