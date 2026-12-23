import SwiftUI

/// Motion tokens from design/motion/motion.json (design.md §9). Each plays once; no loops.
enum Motion {
    /// Panel or button touch-down: sinks 3 pt.
    static let press = Animation.easeOut(duration: 0.09)
    /// Picking or switching a strategy; numbers roll.
    static let strategyChange = Animation.snappy(duration: 0.2)
    /// Quick and Workout slide past each other; also the walkthrough's steps.
    static let screenSlide = Animation.snappy(duration: 0.3)
    /// Stamp drop, critically damped.
    static let stamp = Animation.spring(duration: 0.22, bounce: 0)

    /// A hint fades in; instant when motion is reduced.
    static let hint = Animation.easeOut(duration: 0.18)

    /// Next and Previous set in Deck; also the length of the reduced-motion cross-fade.
    static let deckNext = Animation.easeInOut(duration: 0.18)

    /// Lane resolve duration for a route: 450 ms (1 length), 600 ms (2), 700 ms (compressed).
    static func laneResolveDuration(shownLengths: Int, isCompressed: Bool) -> Duration {
        if isCompressed { return .milliseconds(700) }
        return shownLengths <= 1 ? .milliseconds(450) : .milliseconds(600)
    }
}
