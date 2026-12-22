import SwiftUI

/// Under the two strategies: the rest and every change of the picked one that its panel leaves out
/// (design.md §5). VoiceOver hears all of it from the panel itself.
struct StrategyChangesPanel: View {
    let copy: StrategyCopy

    var body: some View {
        FlowLayout(spacing: Space.rhythm) {
            Text(copy.restText).oddFont(.bodyStrong).frame(minHeight: Space.badgeHeight)
            ForEach(copy.badges.filter { $0 != copy.compactBadge }, id: \.self) { Badge(text: $0) }
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
        .accessibilityHidden(true)
    }
}
