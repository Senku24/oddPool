import SwiftUI

/// A number that differs from the plan: Punch fill with an Ink stroke behind it, plus a heavy
/// underline with Differentiate Without Color (design.md §12.3). Unchanged numbers render plain.
struct ChangedValue: View {
    let text: String
    let isChanged: Bool

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor

    var body: some View {
        if isChanged {
            Text(text)
                .underline(differentiateWithoutColor, pattern: .solid)
                .foregroundStyle(Palette.onFill)
                .padding(.horizontal, Space.rhythm / 2)
                .background(Palette.changed, in: .rect(cornerRadius: Space.rhythm, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: Space.rhythm, style: .continuous)
                        .strokeBorder(Palette.Brand.ink, lineWidth: Space.outline)
                }
        } else {
            Text(text)
        }
    }
}
