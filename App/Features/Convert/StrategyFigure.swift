import SwiftUI

/// "10 × 40 m" with changed numbers marked, numbers rolling when they change (design.md §9).
struct StrategyFigure: View {
    let copy: StrategyCopy
    let style: OddFont

    var body: some View {
        // Whole numbers first: a line that is too long gets smaller, then the distance goes under the
        // count. A number is never cut to "…" (design.md §3).
        ViewThatFits(in: .horizontal) {
            line.oddFont(style)
            line.oddFont(.heading)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) { count }
                HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) { distance }
            }
            .oddFont(.heading)
        }
        .lineLimit(1)
    }

    private var line: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
            count
            distance
        }
    }

    @ViewBuilder private var count: some View {
        if let reps = copy.repsText {
            ChangedValue(text: reps, isChanged: copy.repsChanged)
                .contentTransition(.numericText())
            Text(verbatim: "×")
        }
    }

    @ViewBuilder private var distance: some View {
        ChangedValue(text: copy.distanceText, isChanged: copy.distanceChanged)
            .contentTransition(.numericText())
        Text(copy.distanceUnit).oddFont(.bodyStrong)
    }
}
