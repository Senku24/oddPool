import SwiftUI

/// The portrait card: title, hero, lane and neighbours. Large text drops to hero, next set, lane.
struct DeckCardContent: View {
    let app: AppModel
    let copy: DeckCardCopy
    /// Small phones leave out the set before.
    let showsBefore: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            if app.writeFailed { WriteFailedNotice(app: app) }
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                Text(copy.title).oddFont(.title).foregroundStyle(Palette.text)
                DeckPlanLine(copy: copy)
            }
            .accessibilityHidden(true)
            DeckHeroPanel(copy: copy)
            if dynamicTypeSize.isAccessibilitySize {
                Text(copy.next.line).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                DeckLanePanel(copy: copy)
            } else {
                DeckLanePanel(copy: copy)
                neighbours
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Room for the hard shadow inside a scroll view.
        .padding(.bottom, Space.shadow)
    }

    private var neighbours: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: Space.gutter, verticalSpacing: Space.gutter) {
            if showsBefore, let before = copy.before { row(before) }
            row(copy.next)
        }
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
    }

    private func row(_ neighbour: DeckCardCopy.Neighbour) -> some View {
        GridRow {
            Text(neighbour.title).oddFont(.caption).foregroundStyle(Palette.textSecondary)
            Text(neighbour.text).oddFont(.callout).foregroundStyle(Palette.text)
        }
        .accessibilityElement(children: .combine)
    }
}

/// "Was 4 × 25 m" on a badge, or "As planned".
struct DeckPlanLine: View {
    let copy: DeckCardCopy

    var body: some View {
        Group {
            if copy.isChanged {
                Badge(text: copy.plan)
            } else {
                Text(copy.plan).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                    .frame(minHeight: Space.badgeHeight)
            }
        }
        .accessibilityHidden(true)
    }
}
