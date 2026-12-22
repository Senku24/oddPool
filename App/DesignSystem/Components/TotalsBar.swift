import OddPoolCore
import SwiftUI

/// Planned, actual, signed difference and finish wall for the whole workout (app.md §04).
struct TotalsBar: View {
    let planned: Distance
    let actual: Distance
    /// Actual minus planned.
    let delta: Distance
    let totalLengths: Int
    let finishWall: Wall
    /// The unit the workout was written in; the difference is in it too.
    let plannedUnit: LengthUnit
    /// The unit of what is swum.
    let poolUnit: LengthUnit
    let text: DistanceText

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Space.rhythm) {
                    plannedItem
                    actualItem
                    differenceItem
                    finishItem
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    // Each as wide as it needs: in four equal columns a long difference was cut off.
                    HStack(alignment: .top, spacing: 0) {
                        plannedItem.fixedSize()
                        Spacer(minLength: Space.gutter)
                        actualItem.fixedSize()
                        Spacer(minLength: Space.gutter)
                        differenceItem.fixedSize()
                        Spacer(minLength: Space.gutter)
                        finishItem.fixedSize()
                    }
                    LazyVGrid(columns: [
                        GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading),
                    ]) {
                        plannedItem
                        actualItem
                        differenceItem
                        finishItem
                    }
                }
            }
        }
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var plannedItem: some View {
        item("workout.summary.planned") { Text(text.short(planned, in: plannedUnit)) }
    }

    private var actualItem: some View {
        item("workout.summary.actual") { Text(text.short(actual, in: poolUnit)) }
    }

    private var differenceItem: some View {
        item("workout.summary.difference") { difference }
    }

    private var finishItem: some View {
        item("workout.summary.finish") {
            Label(
                WallText.name(finishWall),
                systemImage: finishWall == .start ? "arrow.left" : "arrow.right"
            )
            .labelStyle(TightLabelStyle())
        }
    }

    @ViewBuilder private var difference: some View {
        let amount = text.short(delta, in: plannedUnit, signed: true)
        if delta == .zero {
            HStack(spacing: Space.rhythm / 2) {
                Text(amount)
                Image(systemName: "checkmark.circle.fill").imageScale(.small)
            }
        } else {
            Badge(text: amount)
        }
    }

    private func item(_ title: LocalizedStringKey, @ViewBuilder value: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            Text(title).oddFont(.caption).foregroundStyle(Palette.textSecondary)
            value().oddFont(.bodyStrong).foregroundStyle(Palette.text).lineLimit(1)
        }
    }

    private var spoken: String {
        let plannedText = text.spoken(planned, in: plannedUnit)
        let actualText = text.spoken(actual, in: poolUnit)
        let wall = WallText.spoken(finishWall)
        let lengths = String(localized: "unit.length \(totalLengths)")
        let difference = SetText.spokenDifference(delta, unit: plannedUnit, text: text)
        return String(localized: "spoken.summary \(plannedText) \(actualText) \(difference) \(lengths) \(wall)")
    }
}

/// Icon and title close together, for the finish wall.
private struct TightLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Space.rhythm / 2) {
            configuration.icon.imageScale(.small)
            configuration.title
        }
    }
}
