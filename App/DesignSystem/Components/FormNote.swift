import SwiftUI

/// A form section's heading or footer. The system's grey is under 4.5:1 on Paper, so it uses ours.
struct FormNote: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View { Text(text).foregroundStyle(Palette.textSecondary) }
}
