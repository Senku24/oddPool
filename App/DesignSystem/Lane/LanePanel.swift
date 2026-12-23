import SwiftUI

/// The Water panel around a lane drawing, with nothing said twice: the text beside it already tells
/// what the drawing shows, so it is silent for VoiceOver (design.md §5).
struct LanePanel: View {
    let route: LaneRoute

    var body: some View {
        LaneView(route: route)
            .foregroundStyle(Palette.onFill)
            .padding(Space.gutter)
            .frame(maxWidth: .infinity)
            .comicSurface(fill: Palette.selected)
            .accessibilityHidden(true)
    }
}
