import SwiftUI

/// What OddPool does, in four steps, on the first launch and from Settings (ADR 0009). It can be skipped
/// at any time and changes nothing by itself.
struct WalkthroughScreen: View {
    /// The last button: "Enter my sets" for someone who has none yet, else "Done".
    let offersFirstSet: Bool
    let onClose: (_ addingFirstSet: Bool) -> Void

    @State private var step = WalkthroughStep.sets
    @AccessibilityFocusState private var isTitleFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        VStack(spacing: Space.margin) {
            StepProgressBar(position: step.rawValue, count: WalkthroughStep.allCases.count)
            HStack {
                if step.previous != nil { control("walkthrough.back") { show(step.previous) } }
                Spacer()
                control("walkthrough.skip") { onClose(false) }
            }
            GeometryReader { proxy in
                ScrollView { content.frame(minHeight: proxy.size.height) }
                    .scrollBounceBehavior(.basedOnSize)
                    // The cards' shadows reach past the edge.
                    .scrollClipDisabled()
            }
            forward
        }
        .foregroundStyle(Palette.text)
        .padding(Space.margin)
        .background { ScreenBackground() }
        .background { SidewaysSwipe { isForward in show(isForward ? step.next : step.previous) } }
        .onAppear { isTitleFocused = true }
    }

    private var content: some View {
        VStack(spacing: Space.margin) {
            WalkthroughPicture(step: step).accessibilityHidden(true)
            Text(step.title).oddFont(.title)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($isTitleFocused)
            Text(step.message).oddFont(.body).foregroundStyle(Palette.textSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, Space.rhythm)
        .id(step)
        .transition(.opacity)
    }

    @ViewBuilder private var forward: some View {
        if step.next != nil {
            Button("walkthrough.next") { show(step.next) }.buttonStyle(ComicButtonStyle())
        } else {
            Button(offersFirstSet ? "walkthrough.finish" : "action.done") { onClose(offersFirstSet) }
                .buttonStyle(ComicButtonStyle(kind: .go))
        }
    }

    private func control(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).oddFont(.bodyStrong).frame(minWidth: Space.hit, minHeight: Space.hit).contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func show(_ next: WalkthroughStep?) {
        guard let next else { return }
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        withAnimation(policy.animation(Motion.screenSlide)) { step = next }
        isTitleFocused = true
    }
}
