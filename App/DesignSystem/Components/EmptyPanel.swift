import SwiftUI

/// An empty state: Flip, a title, one line and what to do next.
struct EmptyPanel<Actions: View>: View {
    let pose: FlipPose
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    @ViewBuilder let actions: Actions

    private static var flipSize: CGFloat { 144 }

    var body: some View {
        VStack(spacing: Space.gutter) {
            FlipView(pose: pose).frame(width: Self.flipSize, height: Self.flipSize)
            Text(title).oddFont(.heading).foregroundStyle(Palette.text)
            Text(message).oddFont(.callout).foregroundStyle(Palette.textSecondary)
            actions
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(Space.margin)
    }
}
