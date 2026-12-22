import OddPoolCore

/// Words about one set shared by Convert, Deck, Share and the Live Activity.
enum SetText {
    /// The label, or "Set 2".
    static func name(_ label: String?, position: Int) -> String {
        label ?? String(localized: "workout.row.setNumber \(position)")
    }

    /// "15 s rest" or "No rest".
    static func rest(seconds: Int) -> String {
        guard seconds > 0 else { return String(localized: "convert.rest.none") }
        let duration = String(localized: "unit.second.short \(seconds)")
        return String(localized: "convert.rest \(duration)")
    }

    /// The rest in a set of `reps`: rest comes between reps only, so one rep has none (app.md §05).
    /// The typed rest is kept for editing.
    static func restBetween(reps: Int, seconds: Int) -> Int { reps > 1 ? seconds : 0 }

    /// "15 seconds rest" or "no rest", for VoiceOver.
    static func spokenRest(seconds: Int) -> String {
        seconds > 0
            ? String(localized: "convert.rest \(spokenSeconds(seconds))") : String(localized: "workout.row.noRest")
    }

    static func spokenSeconds(_ seconds: Int) -> String { String(localized: "unit.second.long \(seconds)") }

    /// Where each rep ends, for sets of more than one rep (design.md §7).
    static func repDetail(reps: Int, lengthsPerRep: Int, startingAt start: Wall) -> String? {
        guard reps > 1 else { return nil }
        if lengthsPerRep.isMultiple(of: 2) {
            return String(localized: "convert.line.everyRep \(WallText.name(start))")
        }
        return String(localized: "convert.line.alternate")
    }

    /// "8 × 50 m".
    static func figure(reps: Int, distance: Distance, unit: LengthUnit, text: DistanceText) -> String {
        "\(reps.formatted(.number.locale(text.locale))) × \(text.short(distance, in: unit))"
    }

    // MARK: Changes

    /// "10 m shorter per swim", or `nil` when unchanged.
    /// Long units when `isSpoken`.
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

    /// "2 more swims" / "1 fewer swim".
    static func repChange(_ change: Int) -> String {
        change > 0 ? String(localized: "unit.extraRep \(change)") : String(localized: "unit.fewerRep \(-change)")
    }

    /// "2 more rest breaks" / "1 fewer rest break".
    static func breakChange(_ change: Int) -> String {
        change > 0 ? String(localized: "unit.extraBreak \(change)") : String(localized: "unit.fewerBreak \(-change)")
    }

    // MARK: Changes, for VoiceOver

    /// "80 metres short", "40 metres over" or "matches the plan".
    static func spokenDifference(_ delta: Distance, unit: LengthUnit, text: DistanceText) -> String {
        guard delta != .zero, let magnitude = try? delta.magnitude else { return String(localized: "spoken.matches") }
        let amount = text.spoken(magnitude, in: unit)
        return delta.ticks < 0
            ? String(localized: "spoken.short \(amount)") : String(localized: "spoken.over \(amount)")
    }

    /// "30 seconds more rest" / "15 seconds less rest".
    static func spokenRestChange(seconds: Int) -> String {
        let amount = spokenSeconds(abs(seconds))
        return seconds > 0
            ? String(localized: "spoken.moreRest \(amount)") : String(localized: "spoken.lessRest \(amount)")
    }

    /// "+30 s", with a true minus sign.
    static func signedSeconds(_ seconds: Int) -> String {
        (seconds < 0 ? DistanceFormatter.minusSign : "+") + String(localized: "unit.second.short \(abs(seconds))")
    }
}
