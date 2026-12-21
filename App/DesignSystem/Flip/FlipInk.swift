import SwiftUI

/// The fixed brand colours Flip is drawn in; the same in light, dark and high contrast.
enum FlipInk: Sendable {
    case ink, paper, cap, flip, belly, shade, punch

    var color: Color {
        switch self {
        case .ink: Palette.Brand.ink
        case .paper: Palette.Brand.paper
        case .cap: Palette.Brand.cap
        case .flip: Palette.Brand.flip
        case .belly: Palette.Brand.flipBelly
        case .shade: Palette.Brand.flipShade
        case .punch: Palette.Brand.punch
        }
    }
}
