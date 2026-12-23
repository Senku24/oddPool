import OddPoolCore

/// Everything a result says about one converted set, so the views only lay text out. Every change to
/// the number of sets, their distance and the rest is stated (agents.md §3).
struct StrategyCopy: Equatable {
    /// "Keep 8 sets", "Keep 400 m", or "Closest to 400 m" when whole lengths miss it.
    let title: String
    /// `nil` for a single swim, which shows only its distance.
    let repsText: String?
    let repsChanged: Bool
    /// One set in the pool's unit: "40".
    let distanceText: String
    let distanceUnit: String
    let distanceChanged: Bool
    /// "10 × 40 m".
    let figure: String
    /// "2 lengths each", or "10 lengths" for a single swim. In another unit than the plan's, the plan's
    /// follows: "4 lengths each (91.44 m)".
    let lengthsEach: String
    /// Where the whole set finishes.
    let finishWall: Wall
    /// "320 m", in the pool's unit.
    let total: String
    /// Every change, in display order. Empty when nothing changed.
    let badges: [String]
    /// One sentence for VoiceOver.
    let spokenSummary: String
    /// Announced when this one is picked: "Keep 400 metres. 10 times 40 metres, 2 more sets."
    let announcement: String

    var isChanged: Bool { repsChanged || distanceChanged }

    /// - Parameters:
    ///   - pool: The pool it was converted for. What is swum shows in its unit; comparisons with the plan
    ///     stay in the plan's unit.
    ///   - startWall: The wall the set begins at: the previous set's finish wall.
    ///   - isInWorkout: The figure is one set of a workout, so its count is not called sets (ADR 0010).
    ///   - heading: Replaces the title, for a result that needed no choice.
    init(
        converted: ConvertedSet, pool: Pool, startingAt startWall: Wall = .start, isInWorkout: Bool = false,
        heading: String? = nil, text: DistanceText
    ) {
        let source = converted.source
        let isOneSwim = converted.reps == 1
        title = heading ?? Self.title(of: converted) { text.short($0, in: $1) }
        repsText = isOneSwim ? nil : converted.reps.formatted(.number.locale(text.locale))
        repsChanged = converted.reps != source.reps
        distanceText = text.number(converted.distancePerRep, in: pool.unit)
        distanceUnit = DistanceText.shortUnit(pool.unit)
        // A single swim has no count to mark, so its distance carries any change.
        distanceChanged = converted.distancePerRep != source.distancePerRep || (isOneSwim && repsChanged)
        figure =
            isOneSwim
            ? text.short(converted.distancePerRep, in: pool.unit)
            : SetText.figure(reps: converted.reps, distance: converted.distancePerRep, unit: pool.unit, text: text)
        lengthsEach = Self.lengthsEach(converted, pool: pool, text: text)
        finishWall = converted.finishWall(startingAt: startWall)
        total = text.short(converted.actualDistance, in: pool.unit)
        badges = Self.changes(converted, isInWorkout: isInWorkout, text: text, isSpoken: false)
        let spokenTitle = heading ?? Self.title(of: converted) { text.spoken($0, in: $1) }
        spokenSummary = Self.spoken(
            converted, title: spokenTitle, pool: pool, finishWall: finishWall, isInWorkout: isInWorkout, text: text)
        let swim = Self.spokenFigure(converted, pool: pool, text: text)
        let count = Self.countChange(converted, isInWorkout: isInWorkout, isSpoken: true)
        announcement = "\(spokenTitle). \([swim, count].compactMap { $0 }.joined(separator: ", "))."
    }

    /// The choice by name, where there is no single result to count: "Keep sets" or "Keep distance".
    static func title(for strategy: Strategy) -> String {
        switch strategy {
        case .keepReps: String(localized: "strategy.keep.title")
        case .matchDistance: String(localized: "strategy.match.title")
        }
    }

    /// `format` writes a distance with short units on screen and long ones for VoiceOver.
    private static func title(of converted: ConvertedSet, _ format: (Distance, LengthUnit) -> String) -> String {
        let source = converted.source
        guard converted.strategy == .matchDistance, !converted.usedFallback else {
            return String(localized: "strategy.keep.count \(source.reps)")
        }
        let planned = format(source.totalDistance, source.unit)
        return converted.delta == .zero
            ? String(localized: "strategy.match.exact \(planned)")
            : String(localized: "strategy.match.near \(planned)")
    }

    private static func lengthsEach(_ converted: ConvertedSet, pool: Pool, text: DistanceText) -> String {
        let count = String(localized: "unit.length \(converted.lengthsPerRep)")
        let lengths = converted.reps == 1 ? count : String(localized: "strategy.lengthsEach \(count)")
        guard converted.source.unit != pool.unit else { return lengths }
        return "\(lengths) (\(text.short(converted.distancePerRep, in: converted.source.unit)))"
    }

    /// "10 times 40 metres", or "200 metres" for a single swim.
    private static func spokenFigure(_ converted: ConvertedSet, pool: Pool, text: DistanceText) -> String {
        let distance = text.spoken(converted.distancePerRep, in: pool.unit)
        return converted.reps == 1 ? distance : String(localized: "spoken.times \(converted.reps) \(distance)")
    }

    /// "10 times 40 metres, 2 lengths each", with the plan's unit too when it is another one.
    static func spokenSwim(_ converted: ConvertedSet, pool: Pool, text: DistanceText) -> String {
        let count = String(localized: "unit.length \(converted.lengthsPerRep)")
        let lengths = converted.reps == 1 ? count : String(localized: "strategy.lengthsEach \(count)")
        let equivalent =
            converted.source.unit == pool.unit ? nil : text.spoken(converted.distancePerRep, in: converted.source.unit)
        return [spokenFigure(converted, pool: pool, text: text), lengths, equivalent].compactMap { $0 }
            .joined(separator: ", ")
    }

    private static func spoken(
        _ converted: ConvertedSet, title: String, pool: Pool, finishWall: Wall, isInWorkout: Bool,
        text: DistanceText
    ) -> String {
        let swim = spokenSwim(converted, pool: pool, text: text)
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(finishWall))")
        let total = String(localized: "spoken.total \(text.spoken(converted.actualDistance, in: pool.unit))")
        let rest = SetText.spokenRest(
            seconds: SetText.restBetween(reps: converted.reps, seconds: converted.source.restSeconds))
        let changes = changes(converted, isInWorkout: isInWorkout, text: text, isSpoken: true)
        return "\(title). \(swim), \(rest), \(ends). \(total)."
            + (changes.isEmpty ? "" : " \(changes.joined(separator: ", ")).")
    }

    /// "80 m less, over 10%", "2 more sets", "10 m shorter each", "30 s more rest". Long units when
    /// `isSpoken`. A change of more than 10% of the planned distance is always called out (app.md §04).
    static func changes(
        _ converted: ConvertedSet, isInWorkout: Bool, text: DistanceText, isSpoken: Bool
    ) -> [String] {
        let source = converted.source
        let repChange = converted.reps - source.reps
        // One swim before and after: its own change is the total's.
        let isOneSwim = converted.reps == 1 && repChange == 0
        let total = SetText.totalChange(converted.delta, unit: source.unit, text: text, isSpoken: isSpoken)
        return [
            converted.warnings.contains(.largeChange)
                ? total.map { String(localized: "badge.over10 \($0)") } : total,
            countChange(converted, isInWorkout: isInWorkout, isSpoken: isSpoken),
            isOneSwim
                ? nil
                : SetText.repDistanceChange(
                    from: source.distancePerRep, to: converted.distancePerRep, unit: source.unit, text: text,
                    isSpoken: isSpoken),
            SetText.restChange(seconds: repChange * source.restSeconds, isSpoken: isSpoken),
        ].compactMap { $0 }
    }

    /// "2 more sets", or "8 × → 10 ×" in a workout. `nil` when the count is the planned one.
    private static func countChange(_ converted: ConvertedSet, isInWorkout: Bool, isSpoken: Bool) -> String? {
        let planned = converted.source.reps
        guard converted.reps != planned else { return nil }
        return isInWorkout
            ? SetText.timesChange(from: planned, to: converted.reps, isSpoken: isSpoken)
            : SetText.repChange(converted.reps - planned)
    }
}
