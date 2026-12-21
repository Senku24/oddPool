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
    let unit: LengthUnit
    let text: DistanceText

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Space.rhythm) { items }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: Space.gutter) { items }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading) { items }
                }
            }
        }
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    @ViewBuilder private var items: some View {
        item("workout.summary.planned") { Text(text.short(planned, in: unit)) }
        item("workout.summary.actual") { Text(text.short(actual, in: unit)) }
        item("workout.summary.difference") { difference }
        item("workout.summary.finish") {
            Label(
                WallText.name(finishWall),
                systemImage: finishWall == .start ? "arrow.left" : "arrow.right"
            )
            .labelStyle(TightLabelStyle())
        }
    }

    @ViewBuilder private var difference: some View {
        let amount = text.short(delta, in: unit, signed: true)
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
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var spoken: String {
        let plannedText = text.spoken(planned, in: unit)
        let actualText = text.spoken(actual, in: unit)
        let wall = WallText.spoken(finishWall)
        let lengths = String(localized: "unit.length \(totalLengths)")
        let magnitude = (try? delta.magnitude).map { text.spoken($0, in: unit) } ?? ""
        let difference =
            if delta == .zero {
                String(localized: "spoken.matches")
            } else if delta.ticks < 0 {
                String(localized: "spoken.short \(magnitude)")
            } else {
                String(localized: "spoken.over \(magnitude)")
            }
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
