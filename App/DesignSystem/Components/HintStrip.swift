import SwiftUI

/// A once-only hint beside what it explains (onboarding-plan.md §4.3): flat, outlined, no shadow.
/// It never covers anything, is not announced, and can always be dismissed.
struct HintStrip: View {
    let text: String
    let onDismiss: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let isLarge = dynamicTypeSize >= .accessibility3
        let layout =
            isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        let shape = RoundedRectangle(cornerRadius: Space.corner, style: .continuous)
        layout {
            Text(text)
                .oddFont(.body)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, Space.rhythm)
                .accessibilityAction(named: Text("hint.dismiss.a11y"), onDismiss)
            Button(action: onDismiss) {
                Group {
                    if isLarge { Text("hint.dismiss") } else { Image(systemName: "xmark") }
                }
                .oddFont(.bodyStrong)
                .frame(minWidth: Space.hit, minHeight: Space.hit)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("hint.dismiss.a11y"))
        }
        .foregroundStyle(Palette.text)
        .padding(.leading, Space.gutter)
        .padding(.trailing, isLarge ? Space.gutter : 0)
        .background(Palette.hint, in: shape)
        .overlay {
            shape.strokeBorder(
                Palette.outline, lineWidth: contrast == .increased ? Space.outlineHighContrast : Space.outline)
        }
    }
}

/// Shows a hint while it is due, with its fade.
struct HintSlot: View {
    let text: String
    let isShown: Bool
    let onDismiss: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        let policy = MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects)
        // A container of its own, so only the hint fades and the results around it do not.
        VStack(spacing: 0) {
            if isShown { HintStrip(text: text, onDismiss: onDismiss).transition(.opacity) }
        }
        .animation(policy.animation(Motion.hint), value: isShown)
    }
}
