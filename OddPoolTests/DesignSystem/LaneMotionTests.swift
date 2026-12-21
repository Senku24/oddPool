import OddPoolCore
import Testing

@testable import OddPool

@Suite("Lane motion")
struct LaneMotionTests {
    @Test("Progress runs 0 to 1, clamps outside, and never waits on a zero duration")
    func progress() {
        #expect(LaneMotion.progress(elapsed: -1, duration: 0.6) == 0)
        #expect(LaneMotion.progress(elapsed: 0.3, duration: 0.6) == 0.5)
        #expect(LaneMotion.progress(elapsed: 5, duration: 0.6) == 1)
        #expect(LaneMotion.progress(elapsed: 0, duration: 0) == 1)
    }

    @Test("Flip lands at a wall and is puzzled mid-pool")
    func finishPose() throws {
        let pool = try Pool(length: .whole(20, .metres), unit: .metres)
        let midPool = LaneRoute(distance: try .whole(50, .metres), pool: pool, startingAt: .start)
        #expect(LaneMotion.finishPose(for: LaneRoute(lengths: 2, startingAt: .start)) == .landing)
        #expect(LaneMotion.finishPose(for: midPool) == .puzzled)
    }
}
