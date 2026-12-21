import SwiftUI

/// The Water lane panel: title and note above the lane drawing, per-rep detail below. Reads as one
/// element with the lane's text equivalent (design.md §5).
struct LanePanel: View {
    let route: LaneRoute
    let title: String
    var note: String?
    var detail: String?
    var marker: String?
    let spokenLabel: String
    var animationID = 0

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    titleText
                    Spacer(minLength: Space.rhythm)
                    noteText
                }
                VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                    titleText
                    noteText
                }
            }
            LaneView(route: route, marker: marker, animationID: animationID)
            if let detail {
                Text(detail).oddFont(.caption)
            }
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(spokenLabel)
    }

    private var titleText: some View { Text(title).oddFont(.bodyStrong) }

    @ViewBuilder private var noteText: some View {
        if let note { Text(note).oddFont(.caption) }
    }
}
