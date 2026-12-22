import SwiftUI

/// A tab's title, on the page as its first line, so it scrolls away with the content.
struct ScreenTitle: View {
    let title: LocalizedStringKey

    var body: some View {
        Text(title).oddFont(.title).foregroundStyle(Palette.text).accessibilityAddTraits(.isHeader)
    }
}

extension View {
    /// Names the screen for iOS without drawing the name in the bar; `ScreenTitle` shows it.
    func unshownNavigationTitle(_ title: LocalizedStringKey) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // An empty title view, because `toolbar(removing: .title)` needs iOS 18.
                ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) }
            }
    }
}
