import SwiftUI

/// A lane rope to pull sideways: one float per step, the current one under Flip (design.md §5
/// NumberField). Walls close it off at both ends.
struct NumberRuler: View {
    let title: LocalizedStringKey
    let scale: NumberScale
    /// `nil` while the field is blank or not a number.
    let value: Int64?
    let onBegin: () -> Void
    let onPick: (Int64) -> Void

    /// Where the ruler is while it moves by hand.
    @State private var moving: CGFloat?
    @State private var facesLeft = false
    @State private var picks = 0
    @ScaledMetric(relativeTo: OddFont.caption.textStyle) private var textScale: CGFloat = 1
    @Environment(\.locale) private var locale
    @Environment(\.playsHaptics) private var playsHaptics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.reducedEffects) private var reducedEffects

    var body: some View {
        let layout = RulerLayout(textScale: textScale)
        let position = moving ?? restingPosition
        ZStack {
            Canvas { context, size in
                layout.draw(scale, at: position, isSet: value != nil, locale: locale, in: &context, size: size)
            }
            FlipView(pose: moving == nil ? .idle : .pushOff, facesLeft: facesLeft)
                .frame(width: RulerLayout.flipSize, height: RulerLayout.flipSize)
                .frame(maxHeight: .infinity, alignment: .top)
            RulerScroller(
                count: scale.count, spacing: layout.spacing, position: restingPosition,
                glidesOnTap: !MotionPolicy(reduceMotion: reduceMotion, reducedEffects: reducedEffects).usesFallbacks,
                onBegin: onBegin, onMove: { moving = $0 }, onPick: pick)
        }
        .frame(height: layout.height)
        .environment(\.layoutDirection, .leftToRight)
        .sensoryFeedback(trigger: picks) { _, _ in playsHaptics ? .selection : nil }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
        .accessibilityValue(value.map { scale.spoken($0, locale: locale) } ?? String(localized: "number.blank"))
        .accessibilityAdjustableAction { direction in
            if let next = scale.value(after: value, isIncrease: direction == .increment) { onPick(next) }
        }
    }

    private var restingPosition: CGFloat { scale.position(of: value ?? scale.resting) }

    private func pick(_ index: Int) {
        picks += 1
        let picked = scale.value(at: index)
        // Flip swims towards the new number.
        if let value, picked != value { facesLeft = picked < value }
        onPick(picked)
    }
}
