import SwiftUI

/// A Punch pill stating a change in words ("80 m short", "2 extra reps"). Never colour alone
/// (design.md §12.3).
struct Badge: View {
    let text: String

    var body: some View {
        Text(text)
            .oddFont(.caption)
            .foregroundStyle(Palette.onFill)
            .padding(.horizontal, Space.rhythm)
            .frame(minHeight: Space.badgeHeight)
            .background(Palette.changed, in: .capsule)
            .overlay { Capsule().strokeBorder(Palette.Brand.ink, lineWidth: Space.outlineThin) }
            .fixedSize(horizontal: false, vertical: true)
    }
}
