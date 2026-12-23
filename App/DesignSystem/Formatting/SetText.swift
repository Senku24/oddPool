import OddPoolCore

/// Words about one set of a workout, shared by Convert, Deck, Share and the Live Activity.
enum SetText {
    /// The name, or "Set 2".
    static func name(_ label: String?, position: Int) -> String {
        label ?? String(localized: "workout.row.setNumber \(position)")
    }

    /// "15 s rest" or "No rest".
    static func rest(seconds: Int) -> String {
        guard seconds > 0 else { return String(localized: "convert.rest.none") }
        let duration = String(localized: "unit.second.short \(seconds)")
        return String(localized: "convert.rest \(duration)")
    }

    /// The rest in `reps` swims: it comes between them only, so a single one has none (app.md §05).
    /// The typed rest is kept for editing.
    static func restBetween(reps: Int, seconds: Int) -> Int { reps > 1 ? seconds : 0 }

    /// "15 seconds rest" or "no rest", for VoiceOver.
    static func spokenRest(seconds: Int) -> String {
        seconds > 0
            ? String(localized: "convert.rest \(spokenSeconds(seconds))") : String(localized: "workout.row.noRest")
    }

    static func spokenSeconds(_ seconds: Int) -> String { String(localized: "unit.second.long \(seconds)") }

    /// "8 × 50 m".
    static func figure(reps: Int, distance: Distance, unit: LengthUnit, text: DistanceText) -> String {
        "\(reps.formatted(.number.locale(text.locale))) × \(text.short(distance, in: unit))"
    }

    // MARK: Changes. Long units when `isSpoken`.

    /// "80 m less" / "40 m more", or `nil` when the total is the planned one.
    static func totalChange(_ delta: Distance, unit: LengthUnit, text: DistanceText, isSpoken: Bool) -> String? {
        guard delta != .zero, let magnitude = try? delta.magnitude else { return nil }
        let amount = isSpoken ? text.spoken(magnitude, in: unit) : text.short(magnitude, in: unit)
        return delta.ticks < 0
            ? String(localized: "strategy.short \(amount)") : String(localized: "strategy.over \(amount)")
    }

    /// "10 m shorter each", or `nil` when unchanged.
    static func repDistanceChange(
        from: Distance, to: Distance, unit: LengthUnit, text: DistanceText, isSpoken: Bool = false
    ) -> String? {
        guard let change = try? to.subtracting(from), change != .zero, let magnitude = try? change.magnitude else {
            return nil
        }
        let amount = isSpoken ? text.spoken(magnitude, in: unit) : text.short(magnitude, in: unit)
        return change.ticks < 0
            ? String(localized: "strategy.repShorter \(amount)") : String(localized: "strategy.repLonger \(amount)")
    }

    /// "2 more sets" / "1 fewer set", for Quick, where 8 × 50 m is 8 sets.
    static func repChange(_ change: Int) -> String {
        change > 0 ? String(localized: "unit.extraRep \(change)") : String(localized: "unit.fewerRep \(-change)")
    }

    /// "8 × → 10 ×", or "10 times instead of 8", for a workout, where 8 × 50 m is one set (ADR 0010).
    static func timesChange(from: Int, to: Int, isSpoken: Bool) -> String {
        isSpoken
            ? String(localized: "spoken.times.changed \(from) \(to)") : String(localized: "times.changed \(from) \(to)")
    }

    /// "30 s more rest" / "15 s less rest", or `nil` when the total rest is the same.
    static func restChange(seconds: Int, isSpoken: Bool = false) -> String? {
        guard seconds != 0 else { return nil }
        let amount =
            isSpoken ? spokenSeconds(abs(seconds)) : String(localized: "unit.second.short \(abs(seconds))")
        return seconds > 0 ? String(localized: "rest.more \(amount)") : String(localized: "rest.less \(amount)")
    }

    /// "80 metres less in total", or "matches the plan".
    static func spokenDifference(_ delta: Distance, unit: LengthUnit, text: DistanceText) -> String {
        totalChange(delta, unit: unit, text: text, isSpoken: true) ?? String(localized: "spoken.matches")
    }
}
