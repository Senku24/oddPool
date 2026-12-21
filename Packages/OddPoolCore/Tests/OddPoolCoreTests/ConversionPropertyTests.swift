import Testing

@testable import OddPoolCore

/// Invariants from app.md §05 over seeded random inputs, plus an exhaustive-search oracle.
@Suite("Conversion properties (P3-08)")
struct ConversionPropertyTests {
    @Test("Every result keeps the §05 invariants", arguments: 0..<8)
    func invariants(seed: UInt64) throws {
        var random = SplitMix64(seed: seed)
        for _ in 0..<500 {
            let input = try RandomInput.make(&random, maximumReps: 200, maximumMetres: 10_000)
            let result = try ConversionEngine.convert(input.set, in: input.pool, options: input.options)
            let again = try ConversionEngine.convert(input.set, in: input.pool, options: input.options)
            #expect(result == again, "deterministic")
            #expect(result.source == input.set, "original input unchanged")
            try checkInvariants(result, input)
        }
    }

    @Test("Optimized solver equals exhaustive search on small inputs", arguments: 0..<8)
    func matchesBruteForce(seed: UInt64) throws {
        var random = SplitMix64(seed: seed &+ 100)
        var fallbacks = 0
        var repChanges = 0
        for index in 0..<300 {
            // Alternate short sets with long ones (up to 200 reps) to keep the oracle fast.
            let input =
                index.isMultiple(of: 2)
                ? try RandomInput.make(&random, maximumReps: 24, maximumMetres: 400)
                : try RandomInput.make(&random, maximumReps: 200, maximumMetres: 60)
            let result = try ConversionEngine.convert(input.set, in: input.pool, options: input.options)
            let oracle = BruteForceSolver.solve(input.set, input.pool, input.options)
            #expect(result.reps == oracle.reps && result.lengthsPerRep == oracle.k, "\(input)")
            #expect(result.usedFallback == oracle.fallback, "\(input)")
            fallbacks += result.usedFallback ? 1 : 0
            repChanges += result.reps != input.set.reps ? 1 : 0
        }
        // Guard against a vacuous oracle: both hard paths must actually be exercised.
        #expect(fallbacks > 0 && repChanges > 0)
    }

    @Test("Workout totals equal the sum of their rows", arguments: 0..<4)
    func conservation(seed: UInt64) throws {
        var random = SplitMix64(seed: seed &+ 200)
        for _ in 0..<100 {
            let first = try RandomInput.make(&random, maximumReps: 50, maximumMetres: 1_000)
            var rows = [first.set]
            for _ in 0..<Int(random.next(below: 9)) {
                rows.append(try RandomInput.make(&random, maximumReps: 50, maximumMetres: 1_000).set)
            }
            let summary = try ConversionEngine.convert(Workout(rows: rows), in: first.pool, options: first.options)
            let lengths = summary.rows.reduce(0) { $0 + $1.converted.totalLengths }
            let actual = summary.rows.reduce(Int64(0)) { $0 + $1.converted.actualDistance.ticks }
            let original = rows.reduce(Int64(0)) { $0 + $1.totalDistance.ticks }
            #expect(summary.totalLengths == lengths)
            #expect(summary.actualDistance.ticks == actual)
            #expect(summary.originalDistance.ticks == original)
            #expect(summary.delta.ticks == actual - original)
            #expect(summary.finishWall == Wall.start.after(lengths: lengths))
            for (index, row) in summary.rows.enumerated().dropFirst() {
                #expect(row.startWall == summary.rows[index - 1].finishWall)
            }
        }
    }

    private func checkInvariants(_ result: ConvertedSet, _ input: RandomInput) throws {
        let pool = input.pool.length.ticks
        let set = input.set
        #expect(result.reps >= 1 && result.lengthsPerRep >= 1, "positive integers")
        #expect(result.distancePerRep.ticks == Int64(result.lengthsPerRep) * pool, "whole lengths per rep")
        #expect(result.actualDistance.ticks % pool == 0, "divisibility")
        #expect(result.actualDistance.ticks == Int64(result.reps) * result.distancePerRep.ticks)
        #expect(result.delta.ticks == result.actualDistance.ticks - set.totalDistance.ticks)
        #expect(result.restBreaks == result.reps - 1)
        #expect(result.restSeconds == set.restSeconds, "rest per break preserved")
        if input.options.returnAfterEachRep { #expect(result.lengthsPerRep % 2 == 0, "even constraint") }
        let effective = set.strategyOverride ?? input.options.strategy
        if effective == .keepReps || result.usedFallback {
            #expect(result.reps == set.reps)
        } else {
            let range = (set.reps + 1) / 2...min(2 * set.reps, 200)
            #expect(set.reps == 1 ? result.reps == 1 : range.contains(result.reps))
            let rep = result.distancePerRep.ticks
            #expect(2 * rep >= set.distancePerRep.ticks && 2 * rep <= 3 * set.distancePerRep.ticks)
        }
        #expect(result.warnings.contains(.largeChange) == (abs(result.delta.ticks) * 10 > set.totalDistance.ticks))
        #expect(result.warnings.contains(.matchDistanceUnavailable) == result.usedFallback)
        let repsChanged = result.reps != set.reps
        #expect(result.warnings.contains(.repsChanged(from: set.reps, to: result.reps)) == repsChanged)
        #expect(
            result.warnings.contains(.repDistanceChanged(from: set.distancePerRep, to: result.distancePerRep))
                == (result.distancePerRep != set.distancePerRep))
        let restChange = ConversionWarning.aggregateRestChanged(
            fromSeconds: (set.reps - 1) * set.restSeconds, toSeconds: (result.reps - 1) * set.restSeconds)
        #expect(result.warnings.contains(restChange) == (repsChanged && set.restSeconds > 0))
        #expect(result.warnings.count == Set(result.warnings).count, "no duplicate warnings")
    }
}

/// Exhaustive oracle: every (r, k) the rules allow, ranked by the full §05 key. Deliberately naive.
enum BruteForceSolver {
    static func solve(_ set: SourceSet, _ pool: Pool, _ options: ConversionOptions) -> (
        reps: Int, k: Int, fallback: Bool
    ) {
        let strategy = set.strategyOverride ?? options.strategy
        if strategy == .matchDistance, let best = best(set, pool, options, match: true) {
            return (best.reps, best.k, false)
        }
        let keep = best(set, pool, options, match: false)
        return (keep?.reps ?? 0, keep?.k ?? 0, strategy == .matchDistance)
    }

    private static func best(
        _ set: SourceSet, _ pool: Pool, _ options: ConversionOptions, match: Bool
    ) -> (reps: Int, k: Int)? {
        let step = options.returnAfterEachRep ? 2 : 1
        let total = set.totalDistance.ticks
        let p = pool.length.ticks
        let d = set.distancePerRep.ticks
        let repRange = match && set.reps > 1 ? Array((set.reps + 1) / 2...min(2 * set.reps, 200)) : [set.reps]
        var best: (key: [Int64], reps: Int, k: Int)?
        for r in repRange {
            let kLimit = Int(total / (Int64(r) * p)) * 2 + 4 * step
            for k in stride(from: step, through: kLimit, by: step) {
                let rep = Int64(k) * p
                if match && (2 * rep < d || 2 * rep > 3 * d) { continue }
                let key = [abs(Int64(r) * rep - total), abs(rep - d), Int64(abs(r - set.reps)), Int64(k), Int64(r)]
                if best == nil || key.lexicographicallyPrecedes(best?.key ?? []) { best = (key, r, k) }
            }
        }
        return best.map { ($0.reps, $0.k) }
    }
}

/// A random valid conversion input.
struct RandomInput: CustomStringConvertible {
    let set: SourceSet
    let pool: Pool
    let options: ConversionOptions

    static func make(_ random: inout SplitMix64, maximumReps: Int, maximumMetres: Int64) throws -> RandomInput {
        let unit: LengthUnit = random.next(below: 4) == 0 ? .yards : .metres
        let pool: Pool
        switch random.next(below: 5) {
        case 0: pool = try Pool(length: .oneThird(ofHundred: unit), unit: unit)
        default:
            // Hundredths of a metre (or tenths of a yard), always inside the 5–100 m bound.
            let ticks =
                unit == .metres
                ? Int64(random.next(below: 9_501) + 500) * 3_000
                : Int64(random.next(below: 1_000) + 60) * 27_432
            pool = try Pool(length: Distance(ticks: ticks), unit: unit)
        }
        let reps = Int(random.next(below: UInt64(maximumReps))) + 1
        let sourceUnit: LengthUnit = random.next(below: 3) == 0 ? .yards : .metres
        let distance: Distance
        switch random.next(below: 6) {
        case 0:
            // A whole number of units plus ⅓, e.g. 33⅓ m.
            let whole = Int64(random.next(below: UInt64(maximumMetres))) + 1
            distance = try Distance(ticks: whole * sourceUnit.ticksPerUnit).adding(
                Distance(ticks: sourceUnit.ticksPerUnit / 3))
        default:
            // Metres in tenths from 1 m; yards in exact 0.05 yd steps from 1.1 yd (ADR 0005).
            if sourceUnit == .metres {
                distance = Distance(ticks: (Int64(random.next(below: UInt64(maximumMetres * 10 - 9))) + 10) * 30_000)
            } else {
                distance = Distance(ticks: (Int64(random.next(below: UInt64(maximumMetres * 20 - 21))) + 22) * 13_716)
            }
        }
        let overrides: [Strategy?] = [nil, nil, nil, nil, .keepReps, .matchDistance]
        let set = try SourceSet(
            reps: reps, distancePerRep: distance, unit: sourceUnit,
            restSeconds: Int(random.next(below: 61)),
            strategyOverride: overrides[Int(random.next(below: UInt64(overrides.count)))])
        let options = ConversionOptions(
            strategy: random.next(below: 2) == 0 ? .keepReps : .matchDistance,
            returnAfterEachRep: random.next(below: 3) == 0)
        return RandomInput(set: set, pool: pool, options: options)
    }

    var description: String {
        "\(set.reps) × \(set.distancePerRep.ticks) ticks in \(pool.length.ticks), \(options)"
    }
}

/// Small deterministic generator so failures reproduce from the seed. No dependencies.
struct SplitMix64 {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    mutating func next(below bound: UInt64) -> UInt64 { next() % bound }
}
