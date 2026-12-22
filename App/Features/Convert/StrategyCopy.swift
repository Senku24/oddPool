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
    /// `nil` for a single swim, which shows only its lengths.
    let repsText: String?
    let repsChanged: Bool
    /// Lengths in each rep: "2".
    let lengthsText: String
    let lengthsChanged: Bool
    /// "lengths", or "length" for one.
    let lengthsUnit: String
    /// "10 × 2 lengths".
    let figure: String
    /// One rep in the pool's unit: "40 m each". In another unit than the plan's, the plan's follows:
    /// "100 yd each (91.44 m)".
    let distanceEach: String
    /// Where the whole set finishes.
    let finishWall: Wall
    /// The rest after each rep: "15 s rest" or "No rest".
    let restText: String
    /// "320 m", in the pool's unit.
    let total: String
    let difference: Difference
    /// Every change, in display order.
    let badges: [String]
    /// The changed rep count in a compact panel: "2 more swims".
    let compactBadge: String?
    /// The changed total rest in a compact panel: "Total rest +30 s".
    let restBadge: String?
    /// One sentence for VoiceOver.
    let spokenSummary: String
    /// Announced when this strategy is picked: "Match distance. 10 times 2 lengths, 2 more swims."
    let announcement: String

    /// - Parameters:
    ///   - pool: The pool it was converted for. What is swum shows in its unit; comparisons with the plan
    ///     stay in the plan's unit.
    ///   - startWall: The wall the set begins at: the previous set's finish wall.
    ///   - heading: Replaces the strategy's name, for a result that needed no choice.
    init(
        converted: ConvertedSet, pool: Pool, startingAt startWall: Wall = .start, heading: String? = nil,
        text: DistanceText
    ) {
        let source = converted.source
        let isOneSwim = converted.reps == 1
        title = heading ?? Self.title(for: converted.usedFallback ? .keepReps : converted.strategy)
        let reps = isOneSwim ? nil : converted.reps.formatted(.number.locale(text.locale))
        repsText = reps
        repsChanged = converted.reps != source.reps
        lengthsText = converted.lengthsPerRep.formatted(.number.locale(text.locale))
        // A single swim has no reps figure to mark, so its lengths carry any change.
        lengthsChanged = converted.distancePerRep != source.distancePerRep || (isOneSwim && repsChanged)
        lengthsUnit =
            converted.lengthsPerRep == 1
            ? String(localized: "strategy.lengths.one") : String(localized: "strategy.lengths.other")
        figure = [reps, "\(lengthsText)\u{00A0}\(lengthsUnit)"].compactMap { $0 }.joined(separator: " × ")
        distanceEach = Self.distanceEach(converted, pool: pool, text: text)
        finishWall = converted.finishWall(startingAt: startWall)
        restText = SetText.rest(
            seconds: SetText.restBetween(reps: converted.reps, seconds: source.restSeconds))
        total = text.short(converted.actualDistance, in: pool.unit)
        difference = Self.difference(converted, text: text)
        badges = Self.badges(converted, text: text)
        let repChange = converted.reps - source.reps
        compactBadge = repChange == 0 ? nil : SetText.repChange(repChange)
        let restChange = repChange * source.restSeconds
        restBadge =
            restChange == 0 ? nil : String(localized: "workout.row.restDelta \(SetText.signedSeconds(restChange))")
        spokenSummary = Self.spoken(converted, title: title, pool: pool, finishWall: finishWall, text: text)
        let swim = Self.spokenLengths(converted)
        announcement =
            [title, [swim, compactBadge].compactMap { $0 }.joined(separator: ", ")]
            .joined(separator: ". ") + "."
    }

    static func title(for strategy: Strategy) -> String {
        switch strategy {
        case .keepReps: String(localized: "strategy.keep.title")
        case .matchDistance: String(localized: "strategy.match.title")
        }
    }

    private static func distanceEach(_ converted: ConvertedSet, pool: Pool, text: DistanceText) -> String {
        let distance = text.short(converted.distancePerRep, in: pool.unit)
        let isOneSwim = converted.reps == 1
        guard converted.source.unit != pool.unit else {
            return isOneSwim ? distance : String(localized: "strategy.lengthsEach \(distance)")
        }
        let equivalent = text.short(converted.distancePerRep, in: converted.source.unit)
        return isOneSwim
            ? "\(distance) (\(equivalent))" : String(localized: "strategy.eachEquivalent \(distance) \(equivalent)")
    }

    /// "10 times 2 lengths", or "10 lengths" for a single swim.
    private static func spokenLengths(_ converted: ConvertedSet) -> String {
        let lengths = String(localized: "unit.length \(converted.lengthsPerRep)")
        return converted.reps == 1 ? lengths : String(localized: "spoken.times \(converted.reps) \(lengths)")
    }

    /// "10 times 2 lengths, 40 metres each", with the plan's unit too when it is another one.
    static func spokenSwim(_ converted: ConvertedSet, pool: Pool, text: DistanceText) -> String {
        let distance = text.spoken(converted.distancePerRep, in: pool.unit)
        let each = converted.reps == 1 ? distance : String(localized: "strategy.lengthsEach \(distance)")
        let equivalent =
            converted.source.unit == pool.unit ? nil : text.spoken(converted.distancePerRep, in: converted.source.unit)
        return [spokenLengths(converted), each, equivalent].compactMap { $0 }.joined(separator: ", ")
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
        if let change = SetText.repDistanceChange(
            from: source.distancePerRep, to: converted.distancePerRep, unit: source.unit, text: text)
        {
            badges.append(change)
        }
        let repChange = converted.reps - source.reps
        if repChange != 0 {
            badges.append(SetText.repChange(repChange))
            badges.append(restChangeText(breaks: repChange, restSeconds: source.restSeconds))
        }
        if converted.warnings.contains(.largeChange) {
            badges.append(String(localized: "badge.review"))
        }
        return badges
    }

    private static func restChangeText(breaks change: Int, restSeconds: Int) -> String {
        let breaks = SetText.breakChange(change)
        guard restSeconds > 0 else { return breaks }
        return String(localized: "badge.withRest \(breaks) \(SetText.signedSeconds(change * restSeconds))")
    }

    private static func spoken(
        _ converted: ConvertedSet, title: String, pool: Pool, finishWall: Wall, text: DistanceText
    ) -> String {
        let swim = spokenSwim(converted, pool: pool, text: text)
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(finishWall))")
        let total = String(localized: "spoken.total \(text.spoken(converted.actualDistance, in: pool.unit))")
        let outcome = SetText.spokenDifference(converted.delta, unit: converted.source.unit, text: text)
        let rest = SetText.spokenRest(
            seconds: SetText.restBetween(reps: converted.reps, seconds: converted.source.restSeconds))
        let changes = spokenChanges(converted, text: text)
        return "\(title). \(swim), \(rest), \(ends). \(total), \(outcome)."
            + (changes.isEmpty ? "" : " \(changes.joined(separator: ", ")).")
    }

    /// The same changes as `badges`, with long units.
    private static func spokenChanges(_ converted: ConvertedSet, text: DistanceText) -> [String] {
        let source = converted.source
        var changes = [
            SetText.repDistanceChange(
                from: source.distancePerRep, to: converted.distancePerRep, unit: source.unit, text: text,
                isSpoken: true)
        ].compactMap { $0 }
        let repChange = converted.reps - source.reps
        if repChange != 0 {
            changes += [SetText.repChange(repChange), SetText.breakChange(repChange)]
            if source.restSeconds > 0 {
                changes.append(SetText.spokenRestChange(seconds: repChange * source.restSeconds))
            }
        }
        if converted.warnings.contains(.largeChange) { changes.append(String(localized: "badge.review")) }
        return changes
    }
}
