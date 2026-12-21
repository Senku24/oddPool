import OddPoolCore

/// Everything a strategy panel says about one converted set (strings.md §3, §14), so the views only
/// lay text out. Every change to reps, rep distance and rest is stated (agents.md §3).
struct StrategyCopy: Equatable {
    /// How the total compares with the plan.
    enum Difference: Equatable {
        case matches
        /// "80 m short" / "40 m over".
        case badge(String)
    }

    let title: String
    let repsText: String
    let repsChanged: Bool
    let repDistanceText: String
    let repDistanceChanged: Bool
    /// The pool's short unit, e.g. "m".
    let unitText: String
    /// "2 lengths each".
    let lengthsEach: String
    /// Where the whole set finishes, starting from Start.
    let finishWall: Wall
    /// The rest after each rep: "15 s rest" or "No rest".
    let restText: String
    /// "320 m".
    let total: String
    let difference: Difference
    /// Every change, in display order.
    let badges: [String]
    /// The one change shown in a compact panel when the total matches: "2 extra reps".
    let compactBadge: String?
    /// One sentence for VoiceOver.
    let spokenSummary: String
    /// Announced when this strategy is picked: "Match distance. 10 times 40 metres, 2 extra reps."
    let announcement: String

    init(converted: ConvertedSet, text: DistanceText) {
        let source = converted.source
        let unit = source.unit
        title = Self.title(for: converted.usedFallback ? .keepReps : converted.strategy)
        repsText = converted.reps.formatted(.number.locale(text.locale))
        repsChanged = converted.reps != source.reps
        repDistanceText = text.number(converted.distancePerRep, in: unit)
        repDistanceChanged = converted.distancePerRep != source.distancePerRep
        unitText = DistanceText.shortUnit(unit)
        let lengths = String(localized: "unit.length \(converted.lengthsPerRep)")
        lengthsEach = String(localized: "strategy.lengthsEach \(lengths)")
        finishWall = converted.finishWall(startingAt: .start)
        restText = Self.restText(seconds: source.restSeconds)
        total = text.short(converted.actualDistance, in: unit)
        difference = Self.difference(converted, text: text)
        badges = Self.badges(converted, text: text)
        let repChange = converted.reps - source.reps
        compactBadge = repChange == 0 ? nil : Self.repChangeText(repChange)
        spokenSummary = Self.spoken(converted, title: title, lengthsEach: lengthsEach, text: text)
        let times = String(
            localized: "spoken.times \(converted.reps) \(text.spoken(converted.distancePerRep, in: unit))")
        announcement =
            [title, [times, compactBadge].compactMap { $0 }.joined(separator: ", ")]
            .joined(separator: ". ") + "."
    }

    static func title(for strategy: Strategy) -> String {
        switch strategy {
        case .keepReps: String(localized: "strategy.keep.title")
        case .matchDistance: String(localized: "strategy.match.title")
        }
    }

    static func restText(seconds: Int) -> String {
        guard seconds > 0 else { return String(localized: "convert.rest.none") }
        let duration = String(localized: "unit.second.short \(seconds)")
        return String(localized: "convert.rest \(duration)")
    }

    /// Per-rep wall detail for sets of more than one rep (design.md §7).
    static func repDetail(_ converted: ConvertedSet) -> String? {
        guard converted.reps > 1 else { return nil }
        if converted.lengthsPerRep.isMultiple(of: 2) {
            return String(localized: "convert.line.everyRep \(WallText.name(.start))")
        }
        return String(localized: "convert.line.alternate")
    }

    private static func difference(_ converted: ConvertedSet, text: DistanceText) -> Difference {
        let delta = converted.delta
        guard delta != .zero, let magnitude = try? delta.magnitude else { return .matches }
        let amount = text.short(magnitude, in: converted.source.unit)
        return .badge(
            delta.ticks < 0
                ? String(localized: "strategy.short \(amount)") : String(localized: "strategy.over \(amount)"))
    }

    private static func badges(_ converted: ConvertedSet, text: DistanceText) -> [String] {
        let source = converted.source
        var badges: [String] = []
        if let change = try? converted.distancePerRep.subtracting(source.distancePerRep), change != .zero,
            let magnitude = try? change.magnitude
        {
            let amount = text.short(magnitude, in: source.unit)
            badges.append(
                change.ticks < 0
                    ? String(localized: "strategy.repShorter \(amount)")
                    : String(localized: "strategy.repLonger \(amount)"))
        }
        let repChange = converted.reps - source.reps
        if repChange != 0 {
            badges.append(repChangeText(repChange))
            badges.append(restChangeText(breaks: repChange, restSeconds: source.restSeconds))
        }
        if converted.warnings.contains(.largeChange) {
            badges.append(String(localized: "badge.review"))
        }
        return badges
    }

    private static func repChangeText(_ change: Int) -> String {
        change > 0 ? String(localized: "unit.extraRep \(change)") : String(localized: "unit.fewerRep \(-change)")
    }

    private static func restChangeText(breaks change: Int, restSeconds: Int) -> String {
        let breaks =
            change > 0
            ? String(localized: "unit.extraBreak \(change)") : String(localized: "unit.fewerBreak \(-change)")
        guard restSeconds > 0 else { return breaks }
        let seconds = change * restSeconds
        let signed = (seconds > 0 ? "+" : "\u{2212}") + String(localized: "unit.second.short \(abs(seconds))")
        return String(localized: "badge.withRest \(breaks) \(signed)")
    }

    private static func spoken(_ converted: ConvertedSet, title: String, lengthsEach: String, text: DistanceText)
        -> String
    {
        let unit = converted.source.unit
        let reps = String(
            localized: "spoken.times \(converted.reps) \(text.spoken(converted.distancePerRep, in: unit))")
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(converted.finishWall(startingAt: .start)))")
        let total = String(localized: "spoken.total \(text.spoken(converted.actualDistance, in: unit))")
        var outcome: String
        if converted.delta == .zero {
            outcome = String(localized: "spoken.matches")
        } else if let magnitude = try? converted.delta.magnitude {
            let amount = text.spoken(magnitude, in: unit)
            outcome =
                converted.delta.ticks < 0
                ? String(localized: "spoken.short \(amount)") : String(localized: "spoken.over \(amount)")
        } else {
            outcome = ""
        }
        var sentence = "\(title). \(reps), \(lengthsEach), \(ends). \(total), \(outcome)."
        let repChange = converted.reps - converted.source.reps
        if repChange != 0 {
            let breaks =
                repChange > 0
                ? String(localized: "unit.extraBreak \(repChange)") : String(localized: "unit.fewerBreak \(-repChange)")
            sentence += " \(repChangeText(repChange)), \(breaks)."
        }
        return sentence
    }
}
