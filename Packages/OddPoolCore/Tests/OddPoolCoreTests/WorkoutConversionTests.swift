import Testing

@testable import OddPoolCore

@Suite("Workout walls and summary (P3-05)")
struct WorkoutConversionTests {
    var twentyMetres: Pool { get throws { try Pool(length: .whole(20, .metres), unit: .metres) } }

    @Test("Two successive 3-length rows end at Far, then Start")
    func parityCarriesAcrossRows() throws {
        let row = try SourceSet(reps: 1, distancePerRep: .whole(60, .metres), unit: .metres, restSeconds: 0)
        let summary = try ConversionEngine.convert(
            Workout(rows: [row, row]), in: try twentyMetres,
            options: ConversionOptions(strategy: .keepReps, returnAfterEachRep: false))
        #expect(summary.rows.map(\.startWall) == [.start, .far])
        #expect(summary.rows.map(\.finishWall) == [.far, .start])
        #expect(summary.finishWall == .start)
    }

    @Test("Full demo (5 rows, Match, 20 m): 1,200 m → 1,200 m, 60 lengths; sprint ends Far, cooldown returns Start")
    func fullDemo() throws {
        let rows = try [(1, 200, 0), (8, 50, 15), (4, 100, 20), (4, 25, 30), (1, 100, 0)].map { reps, metres, rest in
            try SourceSet(reps: reps, distancePerRep: .whole(Int64(metres), .metres), unit: .metres, restSeconds: rest)
        }
        let summary = try ConversionEngine.convert(
            Workout(rows: rows), in: try twentyMetres,
            options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: false))
        #expect(summary.originalDistance == (try Distance.whole(1_200, .metres)))
        #expect(summary.actualDistance == (try Distance.whole(1_200, .metres)))
        #expect(summary.delta == .zero)
        #expect(summary.totalLengths == 60)
        #expect(summary.rows.map(\.converted.totalLengths) == [10, 20, 20, 5, 5])
        #expect(summary.rows[3].finishWall == .far)
        #expect(summary.rows[4].finishWall == .start)
        #expect(summary.finishWall == .start)
    }

    @Test("A per-row override beats the workout strategy")
    func strategyOverride() throws {
        let overridden = try SourceSet(
            reps: 8, distancePerRep: .whole(50, .metres), unit: .metres, restSeconds: 15, strategyOverride: .keepReps)
        let summary = try ConversionEngine.convert(
            Workout(rows: [overridden]), in: try twentyMetres,
            options: ConversionOptions(strategy: .matchDistance, returnAfterEachRep: false))
        #expect(summary.rows[0].converted.strategy == .keepReps)
        #expect(summary.rows[0].converted.reps == 8)
    }

    @Test("Each row converts on its own; no adjustment across rows")
    func noCrossRowAdjustment() throws {
        let row = try SourceSet(reps: 8, distancePerRep: .whole(50, .metres), unit: .metres, restSeconds: 15)
        let options = ConversionOptions(strategy: .keepReps, returnAfterEachRep: false)
        let single = try ConversionEngine.convert(row, in: try twentyMetres, options: options)
        let summary = try ConversionEngine.convert(
            Workout(rows: [row, row, row]), in: try twentyMetres, options: options)
        #expect(summary.rows.allSatisfy { $0.converted == single })
    }
}
