import SwiftUI

/// The two things to do with a result: Swim it, or Share it as a picture. Neither needs a save
/// (app.md §03).
struct ConvertActions: View {
    /// There is a result to swim or share.
    let isReady: Bool
    let onSwim: () -> Void
    let onShare: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Space.gutter) {
                share.fixedSize(horizontal: true, vertical: false)
                swim
            }
            VStack(spacing: Space.gutter) {
                swim
                share
            }
        }
        .disabled(!isReady)
    }

    private var swim: some View {
        Button("action.swim", action: onSwim).buttonStyle(ComicButtonStyle(kind: .go))
    }

    private var share: some View {
        Button("share.title", systemImage: "square.and.arrow.up", action: onShare)
            .buttonStyle(ComicButtonStyle(kind: .secondary))
    }
}
