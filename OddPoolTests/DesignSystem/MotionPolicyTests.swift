import SwiftUI
import Testing

@testable import OddPool

@Suite("Motion policy")
struct MotionPolicyTests {
    @Test("Reduce Motion or Reduced effects use the still fallbacks")
    func fallbacks() {
        #expect(!MotionPolicy(reduceMotion: false, reducedEffects: false).usesFallbacks)
        #expect(MotionPolicy(reduceMotion: true, reducedEffects: false).usesFallbacks)
        #expect(MotionPolicy(reduceMotion: false, reducedEffects: true).usesFallbacks)
        #expect(MotionPolicy(reduceMotion: true, reducedEffects: false).animation(Motion.press) == nil)
    }

    @Test("Lane resolve lasts 450 ms for one length, 600 ms for two, 700 ms compressed")
    func laneDurations() {
        #expect(Motion.laneResolveDuration(shownLengths: 1, isCompressed: false) == .milliseconds(450))
        #expect(Motion.laneResolveDuration(shownLengths: 2, isCompressed: false) == .milliseconds(600))
        #expect(Motion.laneResolveDuration(shownLengths: 3, isCompressed: true) == .milliseconds(700))
    }
}
