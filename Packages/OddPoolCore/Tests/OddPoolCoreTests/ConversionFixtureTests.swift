import Foundation
import Testing

@testable import OddPoolCore

/// app.md §05 / plan.md §7.5 acceptance fixtures. Never edit an expected value without owner approval.
@Suite("Acceptance fixtures (P3-08)")
struct ConversionFixtureTests {
    static let keep = ConversionOptions(strategy: .keepReps, returnAfterEachRep: false)
    static let match = ConversionOptions(strategy: .matchDistance, returnAfterEachRep: false)

    @Test("1,000 m in 17.5 m: 57 lengths, 997.5 m, −2.5 m, Far")
    func thousandInSeventeenPointFive() throws {
        let result = try convert(reps: 1, metres: 1_000, poolTicks: 5_250_000, Self.keep)
        #expect(result.totalLengths == 57)
        #expect(result.actualDistance == Distance(ticks: 299_250_000))
        #expect(result.delta == Distance(ticks: -750_000))
        #expect(result.finishWall(startingAt: .start) == .far)
    }

    @Test("Same with return enabled: 58 lengths, 1,015 m, Start")
    func thousandWithReturn() throws {
        let options = ConversionOptions(strategy: .keepReps, returnAfterEachRep: true)
        let result = try convert(reps: 1, metres: 1_000, poolTicks: 5_250_000, options)
        #expect(result.totalLengths == 58)
        #expect(result.actualDistance == (try Distance.whole(1_015, .metres)))
        #expect(result.delta == (try Distance.whole(15, .metres)))
        #expect(result.finishWall(startingAt: .start) == .start)
    }

    @Test("100 m in 33⅓ m: 3 lengths exactly")
    func hundredInThird() throws {
        let result = try convert(reps: 1, metres: 100, poolTicks: 10_000_000, Self.keep)
        #expect(result.totalLengths == 3)
        #expect(result.delta == .zero)
        #expect(result.warnings.isEmpty)
    }

    @Test("100 m in 33 m: 3 lengths, 99 m")
    func hundredInThirtyThree() throws {
        let result = try convert(reps: 1, metres: 100, poolTicks: 9_900_000, Self.keep)
        #expect(result.totalLengths == 3)
        #expect(result.actualDistance == (try Distance.whole(99, .metres)))
        #expect(result.delta == (try Distance.whole(-1, .metres)))
        #expect(result.warnings == [.repDistanceChanged(from: try .whole(100, .metres), to: try .whole(99, .metres))])
    }

    @Test("100 yd in 25 yd: 4 lengths, 91.44 m equivalent")
    func hundredYards() throws {
        let set = try SourceSet(reps: 1, distancePerRep: Distance.whole(100, .yards), unit: .yards, restSeconds: 0)
        let pool = try Pool(length: Distance.whole(25, .yards), unit: .yards)
        let result = try ConversionEngine.convert(set, in: pool, options: Self.keep)
        #expect(result.totalLengths == 4)
        #expect(result.actualDistance.ticks * 100 == 9_144 * LengthUnit.metres.ticksPerUnit)
        #expect(result.delta == .zero)
    }

    @Test("8 × 50 m in 20 m, Keep reps: 8 × 40 m, 2 lengths, 320 m, −80 m")
    func sampleKeepReps() throws {
        let result = try convert(reps: 8, metres: 50, rest: 15, poolTicks: 6_000_000, Self.keep)
        #expect(result.reps == 8)
        #expect(result.lengthsPerRep == 2)
        #expect(result.distancePerRep == (try Distance.whole(40, .metres)))
        #expect(result.actualDistance == (try Distance.whole(320, .metres)))
        #expect(result.delta == (try Distance.whole(-80, .metres)))
        #expect(
            result.warnings.contains(.repDistanceChanged(from: try .whole(50, .metres), to: try .whole(40, .metres))))
        #expect(result.warnings.contains(.largeChange))
        #expect(!result.warnings.contains { if case .repsChanged = $0 { true } else { false } })
    }

    @Test("8 × 50 m in 20 m, Match: 10 × 40 m, 2 lengths, 400 m, +2 reps, +2 rest breaks")
    func sampleMatchDistance() throws {
        let result = try convert(reps: 8, metres: 50, rest: 15, poolTicks: 6_000_000, Self.match)
        #expect(result.reps == 10)
        #expect(result.lengthsPerRep == 2)
        #expect(result.actualDistance == (try Distance.whole(400, .metres)))
        #expect(result.delta == .zero)
        #expect(result.restBreaks == 9)
        #expect(result.restBreaks - (result.source.reps - 1) == 2)
        #expect(result.restSeconds == 15)
        #expect(result.warnings.contains(.repsChanged(from: 8, to: 10)))
        #expect(result.warnings.contains(.aggregateRestChanged(fromSeconds: 105, toSeconds: 135)))
        #expect(!result.usedFallback)
    }

    @Test("1 × 10 m in 50 m: 1 length, +40 m, prominent warning")
    func shortSwimInLongPool() throws {
        let result = try convert(reps: 1, metres: 10, poolTicks: 15_000_000, Self.keep)
        #expect(result.totalLengths == 1)
        #expect(result.delta == (try Distance.whole(40, .metres)))
        #expect(result.warnings.contains(.largeChange))
    }

    @Test("Match distance that cannot fit shows Keep reps with a warning")
    func matchFallback() throws {
        let result = try convert(reps: 1, metres: 10, poolTicks: 15_000_000, Self.match)
        #expect(result.usedFallback)
        #expect(result.strategy == .matchDistance)
        #expect(result.reps == 1)
        #expect(result.totalLengths == 1)
        #expect(result.warnings.contains(.matchDistanceUnavailable))
    }

    @Test("0, blank, negative and overflow give no result")
    func invalidInputs() {
        let parser = NumberInputParser(locale: Locale(identifier: "en_US"))
        #expect(throws: ValidationError.outOfRange(.distancePerRep)) {
            try SourceSet(
                reps: 1, distancePerRep: parser.distance(from: "0", unit: .metres), unit: .metres, restSeconds: 0)
        }
        #expect(throws: ValidationError.empty) { try parser.distance(from: "", unit: .metres) }
        #expect(throws: ValidationError.negative) { try parser.wholeNumber(from: "-8") }
        #expect(throws: ValidationError.overflow) { try parser.distance(from: "92233720368547758070", unit: .metres) }
        #expect(throws: ValidationError.outOfRange(.reps)) {
            try SourceSet(
                reps: parser.wholeNumber(from: "0"), distancePerRep: .whole(50, .metres), unit: .metres, restSeconds: 0)
        }
    }

    @Test("A single continuous swim stays one rep under Match distance")
    func singleSwimStaysSingle() throws {
        let result = try convert(reps: 1, metres: 25, poolTicks: 6_000_000, Self.match)
        #expect(result.reps == 1)
    }

    @Test("Sprint 4 × 25 m in 20 m, Match: 5 × 20 m")
    func sprintMatch() throws {
        let result = try convert(reps: 4, metres: 25, rest: 30, poolTicks: 6_000_000, Self.match)
        #expect(result.reps == 5)
        #expect(result.lengthsPerRep == 1)
        #expect(result.delta == .zero)
    }

    private func convert(
        reps: Int, metres: Int64, rest: Int = 0, poolTicks: Int64, _ options: ConversionOptions
    ) throws -> ConvertedSet {
        let set = try SourceSet(reps: reps, distancePerRep: .whole(metres, .metres), unit: .metres, restSeconds: rest)
        let pool = try Pool(length: Distance(ticks: poolTicks), unit: .metres)
        return try ConversionEngine.convert(set, in: pool, options: options)
    }
}
