import CoreGraphics
import OddPoolCore
import Testing

@testable import OddPool

@Suite("Lane route geometry")
struct LaneRouteGeometryTests {
    private let frame = CGRect(x: 0, y: 0, width: 300, height: 100)

    @Test("A route starts at the Start wall side and ends at the finish wall side")
    func endpoints() {
        let geometry = LaneRouteGeometry(route: LaneRoute(lengths: 1, startingAt: .start), in: frame)
        #expect(geometry.point(at: 0).x == frame.minX)
        #expect(geometry.point(at: 1).x == frame.maxX)
        let back = LaneRouteGeometry(route: LaneRoute(lengths: 2, startingAt: .start), in: frame)
        #expect(back.point(at: 1).x == frame.minX)
        #expect(back.point(at: 1).y > back.point(at: 0).y)
    }

    @Test("Progress is clamped and moves monotonically along the route")
    func progress() {
        let geometry = LaneRouteGeometry(route: LaneRoute(lengths: 3, startingAt: .start), in: frame)
        #expect(geometry.point(at: -1) == geometry.point(at: 0))
        #expect(geometry.point(at: 2) == geometry.point(at: 1))
        #expect(geometry.totalLength > frame.width * 3)
        #expect(geometry.point(at: 0.1).x > geometry.point(at: 0).x)
    }

    @Test("Heading follows the swim direction and is level on straights")
    func heading() {
        let geometry = LaneRouteGeometry(route: LaneRoute(lengths: 2, startingAt: .start), in: frame)
        #expect(geometry.heading(at: 0.1) == .right)
        #expect(geometry.heading(at: 0.9) == .left)
    }

    @Test("A partial final length stops mid-pool at its fraction")
    func partial() throws {
        let pool = try Pool(length: .whole(20, .metres), unit: .metres)
        let route = LaneRoute(distance: try .whole(50, .metres), pool: pool, startingAt: .start)
        let geometry = LaneRouteGeometry(route: route, in: frame)
        #expect(abs(geometry.point(at: 1).x - frame.midX) < 0.001)
    }
}
