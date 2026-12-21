import CoreGraphics

/// The lane resolve animation's timing and Flip's pose along the route (design.md §9).
enum LaneMotion {
    /// Share of the route spent in the push-off pose.
    static let pushOffShare: CGFloat = 0.12

    /// Ease-in-out progress for `elapsed` of `duration` seconds, clamped to 0...1.
    static func progress(elapsed: Double, duration: Double) -> CGFloat {
        guard duration > 0 else { return 1 }
        let t = min(max(elapsed / duration, 0), 1)
        let eased = t < 0.5 ? 2 * t * t : 1 - pow(-2 * t + 2, 2) / 2
        return CGFloat(eased)
    }

    /// Flip's pose while swimming: push-off, then idle on straights and turn at the walls.
    static func pose(at progress: CGFloat, heading: LaneRouteGeometry.Heading) -> FlipPose {
        if progress < pushOffShare { return .pushOff }
        return heading == .turning ? .turn : .idle
    }

    /// Flip's pose at the end: landing at a wall, puzzled when the distance ends mid-pool.
    static func finishPose(for route: LaneRoute) -> FlipPose {
        route.finish == .midPool ? .puzzled : .landing
    }
}
