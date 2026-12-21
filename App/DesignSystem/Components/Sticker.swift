import SwiftUI

/// A tilted sticker ("SAMPLE"): Paper fill, Ink stroke, black caps (design.md §4–§5). Text stays
/// readable to VoiceOver; the tilt is decoration.
struct Sticker: View {
    let text: String

    var body: some View {
        Text(text)
            .oddFont(.sticker)
            .foregroundStyle(Palette.Brand.ink)
            .padding(.horizontal, Space.rhythm + Space.rhythm / 2)
            .padding(.vertical, Space.rhythm / 2)
            .background(Palette.Brand.paper, in: .rect(cornerRadius: Space.rhythm, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Space.rhythm, style: .continuous)
                    .strokeBorder(Palette.Brand.ink, lineWidth: Space.outlineThin + Space.outlineThin / 3)
            }
            .rotationEffect(.degrees(Space.stickerTilt))
    }
}
