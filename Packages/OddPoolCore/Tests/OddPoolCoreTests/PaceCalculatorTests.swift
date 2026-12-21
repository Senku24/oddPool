import Testing

@testable import OddPoolCore

@Suite("Pace (P3-06)")
struct PaceCalculatorTests {
    @Test("400 m in 8:00 → 2:00 per 100 m and 0:24 per 20 m")
    func fixture() throws {
        let distance = try Distance.whole(400, .metres)
        let per100 = try PaceCalculator.pace(seconds: 480, distance: distance, per: .whole(100, .metres))
        #expect(per100.totalSeconds == 120)
        #expect(per100.minutes == 2 && per100.seconds == 0)
        let perLength = try PaceCalculator.pace(seconds: 480, distance: distance, per: .whole(20, .metres))
        #expect(perLength.minutes == 0 && perLength.seconds == 24)
    }

    @Test("Rounds to the nearest second, halves up, with minute carry")
    func rounding() throws {
        // 61 s for 100 m is 30.5 s per 50 m.
        #expect(
            try PaceCalculator.pace(seconds: 61, distance: .whole(100, .metres), per: .whole(50, .metres)).totalSeconds
                == 31)
        // 1,199 s for 1,000 m is 119.9 s per 100 m: 2:00, not 1:60.
        let carried = try PaceCalculator.pace(
            seconds: 1_199, distance: .whole(1_000, .metres), per: .whole(100, .metres))
        #expect(carried.minutes == 2 && carried.seconds == 0)
        // 100 s for 300 m per 33⅓ m is 11.11 s: 11.
        #expect(
            try PaceCalculator.pace(seconds: 100, distance: .whole(300, .metres), per: .oneThird(ofHundred: .metres))
                .totalSeconds == 11)
    }

    @Test("Zero or negative time or distance is rejected")
    func rejects() throws {
        let hundred = try Distance.whole(100, .metres)
        #expect(throws: ValidationError.outOfRange(.duration)) {
            try PaceCalculator.pace(seconds: 0, distance: hundred, per: hundred)
        }
        #expect(throws: ValidationError.outOfRange(.duration)) {
            try PaceCalculator.pace(seconds: -5, distance: hundred, per: hundred)
        }
        #expect(throws: ValidationError.outOfRange(.paceDistance)) {
            try PaceCalculator.pace(seconds: 60, distance: .zero, per: hundred)
        }
        #expect(throws: ValidationError.outOfRange(.paceDistance)) {
            try PaceCalculator.pace(seconds: 60, distance: hundred, per: .zero)
        }
        // 1 s for 10,000 m would round to 0:00 per 100 m: rejected, never shown as zero.
        #expect(throws: ValidationError.outOfRange(.duration)) {
            try PaceCalculator.pace(seconds: 1, distance: .whole(10_000, .metres), per: .whole(100, .metres))
        }
        #expect(throws: ValidationError.overflow) {
            try PaceCalculator.pace(seconds: .max, distance: Distance(ticks: 1), per: hundred)
        }
    }
}
