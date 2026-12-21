import SwiftUI

/// The canvas colour with halftone corners, behind a whole screen.
struct ScreenBackground: View {
    var body: some View {
        ZStack {
            Palette.canvas
            HalftoneCorners()
        }
        .ignoresSafeArea()
    }
}
