import SwiftUI

/// The SAVED / PINNED stamp: lands, holds about 1.4 s, then fades (design.md §5, §9).
/// With motion reduced it is a static check mark that appears and goes without moving.
struct StampView: View {
    let text: String
    let onFinished: () -> Void

    @State private var isShown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    private static let hold = Duration.milliseconds(1400)
    private static let fade = Duration.milliseconds(200)
    private static let startScale: CGFloat = 1.6
    private static let tilt: Double = -7

    var body: some View {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        Group {
            if policy.usesFallbacks {
                Label(text, systemImage: "checkmark.circle.fill")
            } else {
                Text(text)
            }
        }
        .oddFont(.heading)
        .textCase(.uppercase)
        .foregroundStyle(Palette.onFill)
        .padding(.horizontal, Space.margin)
        .padding(.vertical, Space.rhythm)
        .comicSurface(fill: Palette.action)
        .rotationEffect(.degrees(policy.usesFallbacks ? 0 : Self.tilt))
        .scaleEffect(isShown || policy.usesFallbacks ? 1 : Self.startScale)
        .opacity(isShown ? 1 : 0)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task {
            AccessibilityNotification.Announcement(text).post()
            withAnimation(policy.animation(Motion.stamp)) { isShown = true }
            try? await Task.sleep(for: Self.hold)
            withAnimation(policy.animation(Motion.strategyChange)) { isShown = false }
            try? await Task.sleep(for: Self.fade)
            onFinished()
        }
    }
}
