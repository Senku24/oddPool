import Foundation
import Testing

@testable import OddPoolCore

@Suite("Distance and units (P3-01)")
struct DistanceTests {
    @Test("Tick constants match app.md §05")
    func tickConstants() {
        #expect(LengthUnit.metres.ticksPerUnit == 300_000)
        #expect(LengthUnit.yards.ticksPerUnit == 274_320)
        #expect(Distance.oneThird(ofHundred: .metres).ticks == 10_000_000)
        #expect(Distance.oneThird(ofHundred: .yards).ticks == 9_144_000)
    }

    @Test("Whole units convert to exact ticks")
    func wholeUnits() throws {
        #expect(try Distance.whole(20, .metres).ticks == 6_000_000)
        #expect(try Distance.whole(25, .yards).ticks == 6_858_000)
    }

    @Test("100 yd is exactly 91.44 m")
    func yardsToMetres() throws {
        let hundredYards = try Distance.whole(100, .yards)
        #expect(hundredYards.ticks * 100 == 9_144 * LengthUnit.metres.ticksPerUnit)
    }

    @Test("Checked arithmetic reports overflow instead of trapping")
    func overflow() {
        let huge = Distance(ticks: .max)
        #expect(throws: ValidationError.overflow) { try huge.adding(Distance(ticks: 1)) }
        #expect(throws: ValidationError.overflow) { try huge.multiplied(by: 2) }
        #expect(throws: ValidationError.overflow) { try Distance(ticks: .min).subtracting(Distance(ticks: 1)) }
        #expect(throws: ValidationError.overflow) { try Distance.whole(.max, .metres) }
    }

    @Test("Arithmetic is exact")
    func arithmetic() throws {
        let a = Distance(ticks: 5)
        let b = Distance(ticks: 7)
        #expect(try a.adding(b) == Distance(ticks: 12))
        #expect(try a.subtracting(b) == Distance(ticks: -2))
        #expect(try b.multiplied(by: 3) == Distance(ticks: 21))
        #expect(try Distance(ticks: -4).magnitude == Distance(ticks: 4))
        // Int64.min has no positive counterpart: an error, never a silent clamp to Int64.max.
        #expect(throws: ValidationError.overflow) { try Distance(ticks: .min).magnitude }
        #expect(a < b)
    }

    @Test("Codable shape is {\"ticks\": n} (plan.md §8.2)")
    func codableShape() throws {
        let data = try JSONEncoder().encode(Distance(ticks: 6_000_000))
        #expect(String(decoding: data, as: UTF8.self) == #"{"ticks":6000000}"#)
        #expect(try JSONDecoder().decode(Distance.self, from: data) == Distance(ticks: 6_000_000))
    }

    @Test("Wall opposite flips Start and Far")
    func wallOpposite() {
        #expect(Wall.start.opposite == .far)
        #expect(Wall.far.opposite == .start)
    }
}
