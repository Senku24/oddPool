import SwiftUI

/// "8 × 40 m" with changed numbers marked, numbers rolling when they change (design.md §9).
struct StrategyFigure: View {
    let copy: StrategyCopy
    let style: OddFont

    fileprivate static let minimumScale: CGFloat = 0.6

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
            ChangedValue(text: copy.repsText, isChanged: copy.repsChanged)
                .contentTransition(.numericText())
            Text(verbatim: "×")
            ChangedValue(text: copy.repDistanceText, isChanged: copy.repDistanceChanged)
                .contentTransition(.numericText())
            Text(copy.unitText).oddFont(.bodyStrong)
        }
        .oddFont(style)
        .lineLimit(1)
        // Shrinks rather than truncating a number in a narrow square (design.md §3).
        .minimumScaleFactor(StrategyFigure.minimumScale)
    }
}
