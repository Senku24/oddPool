import SwiftUI

/// One changed set: "8 × 50 m → 10 × 40 m" and what that means.
struct SummaryChangePanel: View {
    let change: SummaryCopy.Change

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            Text(change.name).oddFont(.bodyStrong)
            FlowLayout {
                Text(change.from).foregroundStyle(Palette.textSecondary)
                HStack(spacing: Space.rhythm) {
                    Image(systemName: "arrow.right").imageScale(.small)
                    Text(change.to)
                }
            }
            .oddFont(.bodyStrong)
            FlowLayout { ForEach(change.badges, id: \.self) { Badge(text: $0) } }
        }
        .foregroundStyle(Palette.text)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(change.spoken)
    }
}
