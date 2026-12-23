import SwiftUI

/// Type styles from design.md §3: SF Pro Rounded, tabular digits, scaling with Dynamic Type.
enum OddFont: CaseIterable {
    case deckHero, hero, title, panelHero, cardFigure, heading, body, bodyStrong, callout, caption, sticker

    /// Size at the default text size.
    var size: CGFloat {
        switch self {
        case .deckHero: 88
        case .hero: 56
        case .title: 34
        case .panelHero: 36
        case .cardFigure: 28
        case .heading: 22
        case .body, .bodyStrong: 17
        case .callout: 15
        case .caption: 13
        case .sticker: 12
        }
    }

    var weight: Font.Weight {
        switch self {
        case .deckHero: .black
        case .hero, .title, .panelHero, .cardFigure: .heavy
        case .heading, .bodyStrong, .caption: .bold
        case .body: .medium
        case .callout: .semibold
        case .sticker: .black
        }
    }

    /// The text style the size scales with.
    var textStyle: Font.TextStyle {
        switch self {
        case .deckHero, .hero, .title: .largeTitle
        case .panelHero, .cardFigure: .title
        case .heading: .title2
        case .body, .bodyStrong: .body
        case .callout: .callout
        case .caption: .footnote
        case .sticker: .caption
        }
    }

    /// Largest growth over the default size. Hero numerals stop at about 1.25× so the
    /// controls around them stay usable (design.md §3).
    var maximumScale: CGFloat? {
        switch self {
        case .deckHero, .hero, .panelHero, .cardFigure: 1.25
        default: nil
        }
    }
}

private struct OddFontModifier: ViewModifier {
    let style: OddFont
    @ScaledMetric private var size: CGFloat

    init(style: OddFont) {
        self.style = style
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
    }

    func body(content: Content) -> some View {
        let capped = style.maximumScale.map { min(size, style.size * $0) } ?? size
        content
            .font(.system(size: capped, weight: style.weight, design: .rounded))
            .monospacedDigit()
            .textCase(style == .sticker ? .uppercase : nil)
            .tracking(style == .sticker ? 1 : 0)
    }
}

extension View {
    /// Applies an OddPool type style.
    func oddFont(_ style: OddFont) -> some View {
        modifier(OddFontModifier(style: style))
    }
}
