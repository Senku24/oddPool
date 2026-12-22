import OddPoolCore

/// What the set editor says about one strategy for the set being edited.
struct SetStrategyCopy: Equatable {
    /// "10 × 2 lengths · 40 m each · 400 m · Total matches plan", or why Match distance is not available.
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
            spoken = "\(StrategyCopy.title(for: strategy)). \(shown)"
            return
        }
        let copy = StrategyCopy(converted: converted, pool: pool, startingAt: startWall, text: text)
        let outcome =
            switch copy.difference {
            case .matches: String(localized: "strategy.matches")
            case .badge(let badge): badge
            }
        // A single swim's distance is its total.
        let total = converted.reps == 1 ? nil : copy.total
        shown = [copy.figure, copy.distanceEach, total, outcome].compactMap { $0 }.joined(separator: " · ")
        spoken = copy.spokenSummary
    }
}
