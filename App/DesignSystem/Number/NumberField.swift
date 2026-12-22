import SwiftUI

/// Every number the swimmer enters: a big figure to type into, over a ruler to scroll (design.md §5).
///
/// The text stays the only source: scrolling writes into it, and typing moves the ruler. Nothing typed
/// is changed until the swimmer scrolls. Punch fill while the value is not valid.
struct NumberField: View {
    let title: LocalizedStringKey
    let prompt: Text
    /// Shown after the number; VoiceOver hears it in the title.
    var unit: String?
    let scale: NumberScale
    var isInvalid = false
    /// Shows the title inside the panel. Leave out when a label stands above it.
    var showsTitle = false
    @Binding var text: String

    @FocusState private var isTyping: Bool
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(spacing: 0) {
            figure
                .foregroundStyle(isInvalid ? Palette.onFill : Palette.text)
                .padding(.horizontal, Space.gutter)
                .frame(minHeight: Space.deckButton)
                .contentShape(.rect)
                .onTapGesture { isTyping = true }
            Rectangle().fill(Palette.outline).frame(height: Space.outlineThin)
            NumberRuler(
                title: title, scale: scale, value: scale.value(of: text, locale: locale),
                onBegin: { isTyping = false }, onPick: { text = scale.text(for: $0, locale: locale) }
            )
        }
        .clipShape(.rect(cornerRadius: Space.corner, style: .continuous))
        .comicSurface(fill: isInvalid ? Palette.changed : Palette.surface)
    }

    @ViewBuilder private var figure: some View {
        if showsTitle {
            let layout =
                dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Space.rhythm))
            layout {
                Text(title).oddFont(.bodyStrong).fixedSize(horizontal: false, vertical: true).accessibilityHidden(true)
                number.multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
            }
        } else {
            number
        }
    }

    private var number: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
            TextField(
                title, text: $text, prompt: prompt.foregroundStyle(isInvalid ? Palette.onFill : Palette.textSecondary)
            )
            .oddFont(.panelHero)
            .focused($isTyping)
            .accessibilityLabel(Text(title))
            if let unit { Text(unit).oddFont(.bodyStrong).accessibilityHidden(true) }
        }
    }
}
