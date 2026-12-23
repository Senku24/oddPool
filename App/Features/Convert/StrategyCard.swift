import SwiftUI

/// One of the two ways to swim the set, as a card to tap: "Keep 8 sets" or "Keep 400 m".
struct StrategyCard: View {
    let copy: StrategyCopy
    let isSelected: Bool
    let onChoose: () -> Void

    var body: some View {
        Button(action: onChoose) {
            VStack(alignment: .leading, spacing: Space.rhythm) {
                Text(copy.title).oddFont(.bodyStrong)
                StrategyFigure(copy: copy, style: .cardFigure)
                Text(copy.lengthsEach).oddFont(.callout)
                Text("strategy.total \(copy.total)").oddFont(.callout)
                if !copy.badges.isEmpty {
                    FlowLayout(spacing: Space.rhythm / 2) { ForEach(copy.badges, id: \.self) { Badge(text: $0) } }
                }
            }
            .multilineTextAlignment(.leading)
            .padding(Space.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .buttonStyle(PanelButtonStyle(isSelected: isSelected))
        // On the corner, so it takes no room from the title and the lines of both cards stay level.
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
