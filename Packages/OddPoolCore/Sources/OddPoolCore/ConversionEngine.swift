/// Converts sets and workouts to whole lengths of a pool, exactly as app.md §05 specifies.
///
/// Pure and deterministic. Each row converts on its own; only the finish wall carries
/// from one row to the next.
public enum ConversionEngine {
    /// Converts one set, starting at the Start wall.
    /// - Throws: `ValidationError.overflow`, which validated inputs cannot reach.
    public static func convert(
        _ set: SourceSet, in pool: Pool, options: ConversionOptions
    ) throws(ValidationError) -> ConvertedSet {
        let strategy = set.strategyOverride ?? options.strategy
        let search = try CandidateSearch(set: set, pool: pool, returnAfterEachRep: options.returnAfterEachRep)
        if strategy == .matchDistance, let best = try search.best(reps: search.matchRepRange, withinRepBounds: true) {
            return try makeResult(search, best, strategy: strategy, usedFallback: false)
        }
        let keep = try search.keepReps()
        return try makeResult(search, keep, strategy: strategy, usedFallback: strategy == .matchDistance)
    }

    /// Converts every row and carries the finish wall across rows (never reset between rows).
    /// - Throws: `ValidationError.overflow`, which validated inputs cannot reach.
    public static func convert(
        _ workout: Workout, in pool: Pool, options: ConversionOptions
    ) throws(ValidationError) -> PlanSummary {
        var rows: [ConvertedRow] = []
        var wall = Wall.start
        var original = Distance.zero
        var actual = Distance.zero
        var lengths = 0
        for set in workout.rows {
            let converted = try convert(set, in: pool, options: options)
            let finish = converted.finishWall(startingAt: wall)
            rows.append(ConvertedRow(converted: converted, startWall: wall, finishWall: finish))
            wall = finish
            original = try original.adding(converted.originalDistance)
            actual = try actual.adding(converted.actualDistance)
            lengths += converted.totalLengths
        }
        return PlanSummary(
            rows: rows, originalDistance: original, actualDistance: actual,
            delta: try actual.subtracting(original), totalLengths: lengths, finishWall: wall)
    }

    private static func makeResult(
        _ search: CandidateSearch, _ candidate: Candidate, strategy: Strategy, usedFallback: Bool
    ) throws(ValidationError) -> ConvertedSet {
        let source = search.set
        let repDistance = try search.pool.length.multiplied(by: Int64(candidate.lengthsPerRep))
        let actual = try repDistance.multiplied(by: Int64(candidate.reps))
        let delta = try actual.subtracting(source.totalDistance)
        var warnings: [ConversionWarning] = usedFallback ? [.matchDistanceUnavailable] : []
        if candidate.reps != source.reps {
            warnings.append(.repsChanged(from: source.reps, to: candidate.reps))
            if source.restSeconds > 0 {
                warnings.append(
                    .aggregateRestChanged(
                        fromSeconds: (source.reps - 1) * source.restSeconds,
                        toSeconds: (candidate.reps - 1) * source.restSeconds))
            }
        }
        if repDistance != source.distancePerRep {
            warnings.append(.repDistanceChanged(from: source.distancePerRep, to: repDistance))
        }
        // More than 10% of the planned total: |delta| × 10 > T, kept in integers.
        if try CheckedMath.multiply(CheckedMath.magnitude(delta.ticks), 10) > source.totalDistance.ticks {
            warnings.append(.largeChange)
        }
        return ConvertedSet(
            source: source, strategy: strategy, usedFallback: usedFallback, reps: candidate.reps,
            lengthsPerRep: candidate.lengthsPerRep, distancePerRep: repDistance, actualDistance: actual,
            delta: delta, warnings: warnings)
    }
}
