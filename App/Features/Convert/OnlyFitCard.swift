import SwiftUI

/// The result when there is nothing to pick: the plan fits the pool, or only one way does.
struct OnlyFitCard: View {
    let copy: StrategyCopy

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            HStack {
                Text(copy.title).oddFont(.bodyStrong)
                Spacer(minLength: Space.rhythm)
                Image(systemName: "checkmark.circle.fill").imageScale(.large).accessibilityHidden(true)
            }
            StrategyFigure(copy: copy, style: .panelHero)
            Text("\(copy.lengthsEach) · \(String(localized: "strategy.total \(copy.total)"))").oddFont(.callout)
            if !copy.badges.isEmpty {
                FlowLayout(spacing: Space.rhythm / 2) { ForEach(copy.badges, id: \.self) { Badge(text: $0) } }
            }
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(copy.spokenSummary)
        .accessibilityValue(Text("strategy.selected"))
    }
}
