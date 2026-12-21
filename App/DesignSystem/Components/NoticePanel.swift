import SwiftUI

/// A problem the swimmer should know about, with what to do next.
struct NoticePanel<Actions: View>: View {
    let title: LocalizedStringKey
    var message: LocalizedStringKey?
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            Label(title, systemImage: "exclamationmark.triangle.fill").oddFont(.bodyStrong)
            if let message { Text(message).oddFont(.callout) }
            FlowLayout(spacing: Space.gutter) { actions }
                .buttonStyle(ChipButtonStyle())
        }
        .foregroundStyle(Palette.text)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
    }
}
