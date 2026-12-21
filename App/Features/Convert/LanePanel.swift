import SwiftUI

/// The Water lane panel: title and note above the lane drawing, per-rep detail below. Reads as one
/// element with the lane's text equivalent (design.md §5).
struct LanePanel: View {
    let content: QuickLaneContent
    let animationID: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    title
                    Spacer(minLength: Space.rhythm)
                    note
                }
                VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                    title
                    note
                }
            }
            LaneView(route: content.route, marker: content.marker, animationID: animationID)
            if let detail = content.detail {
                Text(detail).oddFont(.caption)
            }
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(content.title)
        .accessibilityValue(content.spokenLabel)
    }

    private var title: some View { Text(content.title).oddFont(.bodyStrong) }

    @ViewBuilder private var note: some View {
        if let note = content.note { Text(note).oddFont(.caption) }
    }
}
