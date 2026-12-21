import SwiftUI

/// The picked strategy, full width on Water, with every change listed (design.md §5, §8).
struct SelectedStrategyPanel: View {
    let copy: StrategyCopy
    /// The plan fits the pool: titled "Exact fit", no choice was needed.
    let isExactFit: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            HStack {
                Text(isExactFit ? String(localized: "strategy.exactFit") : copy.title).oddFont(.bodyStrong)
                Spacer()
                Image(systemName: "checkmark.circle.fill").imageScale(.large).accessibilityHidden(true)
            }
            StrategyFigure(copy: copy, style: .hero)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    detailLine
                    Spacer(minLength: Space.rhythm)
                    finishLine
                }
                VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                    detailLine
                    finishLine
                }
            }
            .oddFont(.callout)
            if !copy.badges.isEmpty {
                FlowLayout(spacing: Space.rhythm) {
                    ForEach(copy.badges, id: \.self) { Badge(text: $0) }
                }
            }
            FlowLayout(spacing: Space.rhythm) {
                Text("strategy.total \(copy.total)").oddFont(.bodyStrong)
                switch copy.difference {
                case .badge(let text): Badge(text: text)
                case .matches:
                    Label("strategy.matches", systemImage: "checkmark.circle.fill").oddFont(.callout)
                }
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

    private var detailLine: some View {
        Text("\(copy.lengthsEach) · \(copy.restText)")
    }

    private var finishLine: some View {
        let key: LocalizedStringKey = copy.finishWall == .start ? "wall.arrow.start" : "wall.arrow.far"
        return Text(key).oddFont(.bodyStrong)
    }
}
