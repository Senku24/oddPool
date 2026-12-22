import SwiftUI

/// One of the two strategies, as a square panel to tap (design.md §5 StrategyPanel, "pair").
struct StrategySquarePanel: View {
    let copy: StrategyCopy
    let isSelected: Bool
    let onChoose: () -> Void

    var body: some View {
        Button(action: onChoose) {
            VStack(alignment: .leading, spacing: Space.rhythm) {
                Text(copy.title).oddFont(.bodyStrong)
                StrategyFigure(copy: copy, style: .panelHero)
                Text(copy.distanceEach).oddFont(.callout)
                    .foregroundStyle(isSelected ? Palette.onFill : Palette.textSecondary)
                Text(copy.finishWall == .start ? "wall.arrow.start" : "wall.arrow.far").oddFont(.callout)
                FlowLayout(spacing: Space.rhythm) {
                    Text(copy.total).oddFont(.bodyStrong)
                    switch copy.difference {
                    case .badge(let text): Badge(text: text)
                    case .matches: Image(systemName: "checkmark.circle.fill").accessibilityHidden(true)
                    }
                    if let badge = copy.compactBadge { Badge(text: badge) }
                    if let badge = copy.restBadge { Badge(text: badge) }
                }
            }
            .padding(Space.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .buttonStyle(PanelButtonStyle(isSelected: isSelected))
        // On the corner, so it takes no room from the title and the lines of both panels stay level.
        .overlay(alignment: .topTrailing) {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Palette.selected, Palette.onFill)
                    .oddFont(.heading)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .offset(x: Space.rhythm, y: -Space.rhythm)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(copy.spokenSummary)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityValue(isSelected ? Text(verbatim: "") : Text("strategy.notSelected"))
    }
}
