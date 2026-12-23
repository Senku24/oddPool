import OddPoolCore

/// What the editor says about one way to fit the set being edited.
struct SetStrategyCopy: Equatable {
    /// "Keep sets", "Keep 400 m", or the choice's name when it does not fit.
    let title: String
    /// "10 × 40 m · 2 lengths each · 400 m total · 8 × → 10 ×", or that the distance does not fit.
    let shown: String
    let spoken: String

    /// `nil` when the set cannot be converted.
    init?(
        set: SourceSet, strategy: Strategy, pool: Pool, returnAfterEachRep: Bool, startWall: Wall, text: DistanceText
    ) {
        // Without the set's own strategy, which would win over the one asked for.
        guard
            let plain = try? SourceSet(
                reps: set.reps, distancePerRep: set.distancePerRep, unit: set.unit, restSeconds: set.restSeconds),
            let converted = try? ConversionEngine.convert(
                plain, in: pool, options: ConversionOptions(strategy: strategy, returnAfterEachRep: returnAfterEachRep))
        else { return nil }
        if converted.usedFallback {
            shown = String(localized: "workout.row.matchCantFit")
            title = StrategyCopy.title(for: strategy)
            spoken = "\(title). \(shown)"
            return
        }
        let copy = StrategyCopy(converted: converted, pool: pool, startingAt: startWall, isInWorkout: true, text: text)
        let total = String(localized: "strategy.total \(copy.total)")
        // A single swim's distance is its total.
        shown = ([copy.figure, copy.lengthsEach] + (converted.reps == 1 ? [] : [total]) + copy.badges)
            .joined(separator: " · ")
        title = strategy == .keepReps ? StrategyCopy.title(for: strategy) : copy.title
        spoken = copy.spokenSummary
    }
}
