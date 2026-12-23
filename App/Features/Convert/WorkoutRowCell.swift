import OddPoolCore
import SwiftUI

/// One part of the workout: what was written, what to swim, and every change (design.md §5).
struct WorkoutRowCell: View {
    let copy: WorkoutRowCopy

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: Space.rhythm) {
                    words
                    Spacer(minLength: Space.rhythm)
                    VStack(alignment: .trailing, spacing: Space.rhythm / 2) {
                        figure
                        wall
                    }
                }
                VStack(alignment: .leading, spacing: Space.rhythm) {
                    words
                    figure
                    wall
                }
            }
            if !copy.figure.badges.isEmpty || copy.overrideBadge != nil {
                FlowLayout(spacing: Space.rhythm) {
                    if let override = copy.overrideBadge { Badge(text: override, fill: Palette.action) }
                    ForEach(copy.figure.badges, id: \.self) { Badge(text: $0) }
                }
            }
        }
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(copy.spokenSummary)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 4) {
            Text(copy.title).oddFont(.bodyStrong)
            Group {
                Text(copy.figure.lengthsEach)
                Text(copy.detail)
            }
            .oddFont(.caption)
            .foregroundStyle(Palette.textSecondary)
        }
    }

    private var figure: some View {
        StrategyFigure(copy: copy.figure, style: .heading).fixedSize()
    }

    private var wall: some View {
        HStack(spacing: Space.rhythm / 2) {
            Image(systemName: copy.finishWall == .start ? "arrow.left" : "arrow.right").imageScale(.small)
            Text(WallText.name(copy.finishWall))
        }
        .oddFont(.caption)
    }
}
