import SwiftUI

/// Static drawing of a lane at a given route progress.
struct LaneCanvas: View {
    let route: LaneRoute
    let marker: String?
    let progress: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let layout = LaneLayout(size: proxy.size, route: route)
            let geometry = LaneRouteGeometry(route: route, in: layout.routeFrame)
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    layout.drawRopes(in: &context)
                    layout.drawWalls(in: &context)
                    if progress >= 1 { layout.drawGhost(in: &context, geometry: geometry) }
                    context.stroke(
                        geometry.path.trimmedPath(from: 0, to: progress), with: .color(Palette.Brand.ink),
                        style: StrokeStyle(lineWidth: LaneLayout.routeWidth, lineCap: .round, lineJoin: .round))
                }
                wallLabels(layout)
                if route.isCompressed, progress >= 1 { countPill(layout) }
                flip(geometry: geometry, layout: layout)
            }
        }
    }

    private func flip(geometry: LaneRouteGeometry, layout: LaneLayout) -> some View {
        let point = geometry.point(at: progress)
        let heading = geometry.heading(at: progress)
        let finished = progress >= 1
        let pose = finished ? LaneMotion.finishPose(for: route) : LaneMotion.pose(at: progress, heading: heading)
        let facesLeft = (route.rows.last?.towardFar == false && finished) || (!finished && heading == .left)
        return FlipView(pose: pose, facesLeft: facesLeft)
            .frame(width: LaneLayout.flipSize, height: LaneLayout.flipSize)
            .position(x: point.x, y: point.y - LaneLayout.flipLift)
    }

    private func wallLabels(_ layout: LaneLayout) -> some View {
        ZStack(alignment: .topLeading) {
            Text("wall.start").position(x: layout.startWall.midX, y: layout.labelY)
            Text("wall.far").position(x: layout.farWall.midX, y: layout.labelY)
            if let marker, let x = layout.ghostX(route: route) {
                Text(marker).position(x: x, y: layout.labelY)
            }
        }
        .oddFont(.caption)
        .foregroundStyle(Palette.Brand.ink)
    }

    private func countPill(_ layout: LaneLayout) -> some View {
        let count = route.totalLengths
        let text =
            route.finish == .midPool
            ? String(localized: "lane.countPill.partial \(route.wholeLengths)")
            : String(localized: "unit.length \(count)")
        return Text(text)
            .oddFont(.caption)
            .foregroundStyle(Palette.Brand.ink)
            .padding(.horizontal, Space.rhythm)
            .background(Palette.Brand.paper, in: .capsule)
            .overlay { Capsule().strokeBorder(Palette.Brand.ink, lineWidth: Space.outlineThin) }
            .position(x: layout.routeFrame.midX, y: layout.countPillY)
    }
}
