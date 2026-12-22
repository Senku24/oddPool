import SwiftUI

/// One large number on Pace, with its unit inside the box. Punch fill while its value is not valid.
struct PaceField: View {
    let title: LocalizedStringKey
    let prompt: Text
    /// Shown after the number; VoiceOver hears it in the title.
    let unit: String
    let isInvalid: Bool
    @Binding var text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
            TextField(
                title, text: $text, prompt: prompt.foregroundStyle(isInvalid ? Palette.onFill : Palette.textSecondary)
            )
            .oddFont(.panelHero)
            .accessibilityLabel(Text(title))
            Text(unit).oddFont(.bodyStrong).accessibilityHidden(true)
        }
        .foregroundStyle(isInvalid ? Palette.onFill : Palette.text)
        .padding(.horizontal, Space.gutter)
        .frame(minHeight: Space.deckButton)
        .comicSurface(fill: isInvalid ? Palette.changed : Palette.surface)
    }
}
