import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// The steps a number can be scrolled to, and which of them a scroll picks (design.md §5 NumberField).
@Suite("Number ruler")
struct NumberScaleTests {
    private let locale = Locale(identifier: "en_GB")
    private static let scales: [NumberScale] =
        [.reps, .restSeconds, .minutes, .seconds]
        + LengthUnit.allCases.flatMap { [NumberScale.swimDistance($0), .poolLength($0)] }

    @Test(
        "Every step reads back exactly from the text it writes", arguments: scales,
        ["en_GB", "de_DE", "ar_EG", "fr_FR"])
    func roundTrip(scale: NumberScale, language: String) {
        let locale = Locale(identifier: language)
        for index in 0..<scale.count {
            let value = scale.value(at: index)
            #expect(scale.value(of: scale.text(for: value, locale: locale), locale: locale) == value)
        }
    }

    @Test("Scales stay inside the product limits and reach their ends")
    func limits() {
        #expect(NumberScale.reps.first == 1 && NumberScale.reps.last == 200)
        #expect(NumberScale.restSeconds.first == 0 && NumberScale.restSeconds.last == 600)
        #expect(NumberScale.seconds.last == 59 && NumberScale.minutes.last == 999)
        for unit in LengthUnit.allCases {
            let (swim, pool) = (NumberScale.swimDistance(unit), NumberScale.poolLength(unit))
            #expect(InputLimits.distancePerRepTicks.contains(swim.first))
            #expect(InputLimits.distancePerRepTicks.contains(swim.last))
            #expect(InputLimits.poolLengthTicks.contains(pool.first) && InputLimits.poolLengthTicks.contains(pool.last))
            #expect(pool.first % unit.ticksPerUnit == 0 && swim.first == 25 * unit.ticksPerUnit)
        }
        #expect(NumberScale.poolLength(.metres).count == 96)
    }

    @Test("Seconds have two digits; long distances are grouped")
    func texts() {
        #expect(NumberScale.seconds.text(for: 5, locale: locale) == "05")
        let scale = NumberScale.swimDistance(.metres)
        #expect(scale.text(for: scale.last, locale: locale) == "10,000")
        #expect(scale.spoken(scale.first, locale: locale) == "25 metres")
    }

    @Test("Typed values may lie between steps; VoiceOver then moves to the nearest step in its direction")
    func adjusting() throws {
        let scale = NumberScale.swimDistance(.metres)
        let typed = try #require(scale.value(of: "33⅓", locale: locale))
        let metre = LengthUnit.metres.ticksPerUnit
        #expect(scale.position(of: typed) > 0 && scale.position(of: typed) < 1)
        #expect(scale.value(after: typed, isIncrease: true) == 50 * metre)
        #expect(scale.value(after: typed, isIncrease: false) == 25 * metre)
        #expect(scale.value(after: 50 * metre, isIncrease: false) == 25 * metre)
        #expect(scale.value(after: scale.first, isIncrease: false) == nil)
        #expect(scale.value(after: scale.last, isIncrease: true) == nil)
        #expect(scale.value(after: 10 * metre, isIncrease: true) == scale.first)
        #expect(scale.value(after: nil, isIncrease: true) == 100 * metre)
        #expect(scale.value(of: "", locale: locale) == nil && scale.value(of: "abc", locale: locale) == nil)
    }

    @Test("Brushing the ruler picks nothing and goes back, even from between two steps")
    func nudge() {
        var drag = RulerDrag(start: 0.33, count: 10)
        #expect(drag.move(to: 0.7) == nil && drag.index == nil)
        #expect(drag.restingPosition(for: 0.7) == 0.33)
    }

    @Test("A drag picks each step once, can come back to where it began, and stops at both ends")
    func drag() {
        var drag = RulerDrag(start: 3, count: 10)
        #expect(drag.move(to: 3.4) == nil)
        #expect(drag.move(to: 3.6) == 4)
        #expect(drag.move(to: 4.2) == nil)
        #expect(drag.move(to: 3.1) == 3)
        #expect(drag.move(to: 12) == 9 && drag.move(to: 14) == nil)
        #expect(drag.move(to: -2) == 0)
        #expect(drag.restingPosition(for: 5.4) == 5 && drag.restingPosition(for: 99) == 9)
        #expect(drag.restingPosition(for: -3) == 0)
    }
}
