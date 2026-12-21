import SwiftUI

/// One segment per set: done filled, current on Cap, the rest outlined. Decorative to VoiceOver;
/// the card says "Set 4 of 5".
struct DeckProgressBar: View {
    /// 0-based.
    let position: Int
    let count: Int

    private static let height: CGFloat = 8

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index < position ? Palette.text : index == position ? Palette.action : Palette.surface)
                    .overlay { Capsule().strokeBorder(Palette.text, lineWidth: Space.outlineThin) }
            }
        }
        .frame(height: Self.height)
        .accessibilityHidden(true)
    }

    /// Long workouts close the gaps so every segment still shows.
    private var spacing: CGFloat { count > 15 ? 2 : Space.rhythm / 2 }
}
