import SwiftUI

/// "8 × 2 lengths" with changed numbers marked, numbers rolling when they change (design.md §9).
struct StrategyFigure: View {
    let copy: StrategyCopy
    let style: OddFont

    var body: some View {
        // Whole numbers first: where the line is too long, "lengths" goes under it, then it all gets
        // smaller. A number is never cut to "…" (design.md §3).
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
                numbers
                unit
            }
            .oddFont(style)
            stacked.oddFont(style)
            stacked.oddFont(.heading)
        }
        .lineLimit(1)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) { numbers }
            unit
        }
    }

    @ViewBuilder private var numbers: some View {
        if let reps = copy.repsText {
            ChangedValue(text: reps, isChanged: copy.repsChanged)
                .contentTransition(.numericText())
            Text(verbatim: "×")
        }
        ChangedValue(text: copy.lengthsText, isChanged: copy.lengthsChanged)
            .contentTransition(.numericText())
    }

    private var unit: some View {
        Text(copy.lengthsUnit).oddFont(.bodyStrong)
    }
}
