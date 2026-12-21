import SwiftUI

/// The Cap pill naming the pool, with a chevron (design.md §5). Used as a menu or button label.
struct PoolChip: View {
    /// Already-formatted pool text, e.g. "20 m pool".
    let title: String

    var body: some View {
        HStack(spacing: Space.rhythm / 2) {
            Text(title)
            Image(systemName: "chevron.down").imageScale(.small).fontWeight(.bold)
        }
        .oddFont(.callout)
        .foregroundStyle(Palette.onFill)
        .padding(.horizontal, Space.gutter)
        .frame(minHeight: Space.chipHeight)
        .comicSurface(fill: Palette.action, cornerRadius: Space.chipHeight / 2)
        .frame(minHeight: Space.hit)
    }
}
