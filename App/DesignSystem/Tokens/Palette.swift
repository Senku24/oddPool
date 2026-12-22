import SwiftUI

/// Semantic colours from design.md §2.3. Features use these names only, never hex values.
///
/// Each colour lives in `Assets.xcassets/Palette` with light, dark and Increase Contrast variants.
enum Palette {
    /// Screen background: Paper in light, Night in dark.
    static let canvas = Color("Canvas")
    /// Panels and sheets.
    static let surface = Color("Surface")
    /// Body text.
    static let text = Color("TextPrimary")
    /// Secondary text; full strength with Increase Contrast.
    static let textSecondary = Color("TextSecondary")
    /// Comic outlines: Ink in light, Mist in dark, Paper in dark with Increase Contrast.
    static let outline = Color("Outline")
    /// Hard offset shadow, no blur.
    static let shadow = Color("HardShadow")
    /// Selected panels and the lane fill (Water).
    static let selected = Color("Selected")
    /// Hint strips: a Water tint on Paper, the panel colour in dark.
    static let hint = Color("Hint")
    /// Primary action and the pool chip (Cap).
    static let action = Color("Action")
    /// Buttons that open Deck: green for go.
    static let go = Color("Go")
    /// Changed-value markers and badges (Punch).
    static let changed = Color("Changed")
    /// Text and outlines on Water, Cap, Go and Punch fills: always Ink, in both modes.
    static let onFill = Color("OnFill")
    /// Halftone dots at the canvas corners.
    static let halftone = Color("Halftone")

    /// Fixed brand colours for Flip and the lane art, the same in every mode.
    enum Brand {
        static let ink = Color("BrandInk")
        static let paper = Color("BrandPaper")
        static let water = Color("BrandWater")
        static let cap = Color("BrandCap")
        static let punch = Color("BrandPunch")
        static let flip = Color("BrandFlip")
        static let flipBelly = Color("BrandFlipBelly")
        static let flipShade = Color("BrandFlipShade")
    }
}
