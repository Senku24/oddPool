import CoreGraphics

/// Spacing, shape and size tokens from design.md §4. No magic numbers in feature code.
enum Space {
    /// Outer screen margin.
    static let margin: CGFloat = 16
    /// Gap between panels.
    static let gutter: CGFloat = 12
    /// Vertical rhythm; every vertical gap is a multiple.
    static let rhythm: CGFloat = 8
    /// Comic outline width.
    static let outline: CGFloat = 2.5
    /// Outline width with Increase Contrast.
    static let outlineHighContrast: CGFloat = 3.5
    /// Pressed outline used instead of movement when motion is reduced.
    static let outlinePressed: CGFloat = 4
    /// Outline on badges and stickers.
    static let outlineThin: CGFloat = 1.5
    /// Panel, button and card corner radius.
    static let corner: CGFloat = 14
    /// Hard shadow offset, down and right.
    static let shadow: CGFloat = 4
    /// How far a pressed panel sinks.
    static let pressDepth: CGFloat = 3
    /// Minimum target.
    static let hit: CGFloat = 44
    /// Minimum height of primary buttons and Deck buttons.
    static let deckButton: CGFloat = 56
    /// Pool chip height.
    static let chipHeight: CGFloat = 32
    /// Badge height.
    static let badgeHeight: CGFloat = 24
    /// Opacity of disabled surfaces (never faded yellow: disabled drops the fill colour).
    static let disabledOpacity: Double = 0.6
    /// Sticker tilt in degrees.
    static let stickerTilt: Double = -4
}
