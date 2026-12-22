import OddPoolCore

/// One set of a saved plan as it will be swum: the row as written, the confirmed result, and the
/// walls it runs between. Deck, Share and the Live Activity all read this.
struct PlanSet: Hashable, Sendable {
    /// 1-based place in the workout.
    let position: Int
    let label: String?
    /// The row as written. What was planned, and how far the set is from it, show in its unit.
    let source: SourceSet
    /// The pool's unit. What is swum shows in it.
    let poolUnit: LengthUnit
    let reps: Int
    let lengthsPerRep: Int
    let distancePerRep: Distance
    let actual: Distance
    let startWall: Wall
    let finishWall: Wall
    /// Lengths in all earlier sets.
    let lengthsBefore: Int

    var totalLengths: Int { reps * lengthsPerRep }
    /// Rest between reps; none for a single rep.
    var restSeconds: Int { SetText.restBetween(reps: reps, seconds: source.restSeconds) }
    var repsChanged: Bool { reps != source.reps }
    var repDistanceChanged: Bool { distancePerRep != source.distancePerRep }
    var isChanged: Bool { repsChanged || repDistanceChanged }
}

extension SavedPlan {
    /// The sets in swim order, from the confirmed results.
    var sets: [PlanSet] {
        var wall = Wall.start
        var lengths = 0
        return zip(sourceRows, confirmedResults).enumerated().map { index, pair in
            let (row, result) = pair
            let set = PlanSet(
                position: index + 1, label: row.label, source: row.set, poolUnit: pool.unit,
                reps: result.reps, lengthsPerRep: result.lengthsPerRep,
                // Checked when the plan was converted or decoded.
                distancePerRep: Distance(ticks: pool.length.ticks &* Int64(result.lengthsPerRep)),
                actual: result.actual, startWall: wall, finishWall: result.finishWall, lengthsBefore: lengths)
            wall = result.finishWall
            lengths += set.totalLengths
            return set
        }
    }

    /// Sum of the distances as written. `InputLimits` keep it far from `Int64`'s range.
    var plannedDistance: Distance { Distance(ticks: sourceRows.reduce(0) { $0 &+ $1.set.totalDistance.ticks }) }

    /// Actual minus planned.
    var delta: Distance { Distance(ticks: actualDistance.ticks &- plannedDistance.ticks) }

    /// The unit the planned total is shown in: the one all rows share, else the pool's.
    var plannedUnit: LengthUnit { sourceRows.sharedUnit ?? pool.unit }
}
