import SwiftUI

/// One unchosen strategy, as a square panel to tap (design.md §5 StrategyPanel, "unchosen pair").
struct StrategySquarePanel: View {
    let copy: StrategyCopy
    let onChoose: () -> Void

    var body: some View {
        Button(action: onChoose) {
            VStack(alignment: .leading, spacing: Space.rhythm) {
                Text(copy.title).oddFont(.bodyStrong)
                StrategyFigure(copy: copy, style: .panelHero)
                Text(copy.lengthsEach).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                Spacer(minLength: 0)
                FlowLayout(spacing: Space.rhythm) {
                    Text(copy.total).oddFont(.bodyStrong)
                    switch copy.difference {
                    case .badge(let text): Badge(text: text)
                    case .matches:
                        if let badge = copy.compactBadge {
                            Badge(text: badge)
                        } else {
                            Image(systemName: "checkmark.circle.fill").accessibilityHidden(true)
                        }
                    }
                }
            }
            .padding(Space.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(PanelButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(copy.spokenSummary)
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(Text("strategy.notSelected"))
    }
}
