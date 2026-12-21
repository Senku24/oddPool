import SwiftUI

/// Decides whether motion plays or the still fallback is shown (design.md §9).
///
/// Reduce Motion (iOS) and Reduced effects (in-app setting) both use the fallbacks.
struct MotionPolicy: Equatable {
    var reduceMotion: Bool
    var reducedEffects: Bool

    /// True when animations should be replaced by their end state.
    var usesFallbacks: Bool { reduceMotion || reducedEffects }

    /// `animation`, or `nil` (instant) when fallbacks apply.
    func animation(_ animation: Animation) -> Animation? {
        usesFallbacks ? nil : animation
    }
}

extension EnvironmentValues {
    /// The in-app Reduced effects setting (Settings, P8). Off by default.
    @Entry var reducedEffects = false
}
