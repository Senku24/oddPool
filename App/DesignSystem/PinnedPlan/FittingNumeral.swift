import SwiftUI

/// A number at the largest size that fits. It is never cut short into a different number: when no
/// size fits, the goggles stand in for it.
struct FittingNumeral: View {
    let value: Int
    /// Largest first.
    let sizes: [CGFloat]

    /// Digits are about this much of the font size tall; the rest of the line is empty.
    private static let digitHeight: CGFloat = 0.76

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(sizes, id: \.self) { size in
                Text(value, format: .number)
                    .font(.system(size: size, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize()
                    .frame(height: size * Self.digitHeight)
            }
            GogglesMark()
        }
    }
}
