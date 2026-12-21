import SwiftUI

/// An inline error under its field: warning glyph, one line, Punch fill (design.md §5).
struct FieldError: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .oddFont(.callout)
            .foregroundStyle(Palette.onFill)
            .padding(Space.rhythm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.changed, in: .rect(cornerRadius: Space.rhythm, style: .continuous))
    }
}
