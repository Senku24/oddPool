import CoreGraphics

/// One scroll of a ruler by hand, from touch to rest: which steps it picks and where it stops.
///
/// Positions are in steps. A nudge of less than half a step picks nothing and goes back, so brushing
/// past a ruler never changes a number, not even one typed between two steps.
struct RulerDrag: Equatable {
    /// Where the ruler was when it was touched.
    let start: CGFloat
    /// Steps on the ruler.
    let count: Int
    /// The step picked last.
    private(set) var index: Int?

    init(start: CGFloat, count: Int) {
        self.start = start
        self.count = count
    }

    /// Call for every movement. Returns a step when it is newly picked.
    mutating func move(to position: CGFloat) -> Int? {
        guard index != nil || abs(position - start) >= 0.5 else { return nil }
        let nearest = nearestIndex(to: position)
        guard nearest != index else { return nil }
        index = nearest
        return nearest
    }

    /// Where to stop when the finger lifts and the ruler would glide to `position`.
    func restingPosition(for position: CGFloat) -> CGFloat {
        if index == nil, abs(position - start) < 0.5 { return start }
        return CGFloat(nearestIndex(to: position))
    }

    private func nearestIndex(to position: CGFloat) -> Int {
        Int(min(max(position.rounded(), 0), CGFloat(count - 1)))
    }
}
