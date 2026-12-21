import SwiftUI

/// The lane drawing (design.md §5, §7): Start wall on the left, Far on the right, lane ropes, the
/// route and Flip at the finish. Mid-pool routes add the ghost marker; long routes a count pill.
///
/// When `animationID` changes, Flip swims the route once (450–700 ms). A change while swimming
/// cancels the motion and jumps to the end state. Reduce Motion and Reduced effects show the end
/// state only. Decorative to VoiceOver: the owner supplies the text equivalent.
struct LaneView: View {
    let route: LaneRoute
    /// Text under the ghost marker, e.g. "10 m".
    var marker: String?
    /// Changes when a new result should play the resolve motion.
    var animationID: Int = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects
    @State private var animationStart: Date?

    var body: some View {
        TimelineView(.animation(paused: animationStart == nil)) { timeline in
            LaneCanvas(route: route, marker: marker, progress: progress(at: timeline.date))
        }
        .frame(height: LaneLayout.height)
        // Fixed-height drawing: its labels stop growing here; the panel text around it does not.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
        .task(id: animationID) { await play() }
    }

    private var duration: Duration {
        Motion.laneResolveDuration(shownLengths: route.rows.count, isCompressed: route.isCompressed)
    }

    private func progress(at date: Date) -> CGFloat {
        guard let animationStart else { return 1 }
        let seconds = Double(duration.components.seconds) + Double(duration.components.attoseconds) * 1e-18
        return LaneMotion.progress(elapsed: date.timeIntervalSince(animationStart), duration: seconds)
    }

    private func play() async {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        // A change arriving mid-swim (or any change with motion reduced) jumps to the end state.
        guard !policy.usesFallbacks, animationStart == nil else {
            animationStart = nil
            return
        }
        animationStart = .now
        try? await Task.sleep(for: duration)
        if !Task.isCancelled { animationStart = nil }
    }
}
