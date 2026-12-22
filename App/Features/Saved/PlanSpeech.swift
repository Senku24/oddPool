import OddPoolCore

/// What VoiceOver says about a saved plan: the same facts as its card, with long units and wall names.
enum PlanSpeech {
    /// "Pool, 20 metres", "55 lengths", "Swim 1,100 metres", "Planned 1,200 metres", "ends at the far wall".
    static func totals(of plan: SavedPlan, text: DistanceText) -> [String] {
        let actual = text.spoken(plan.actualDistance, in: plan.totalsUnit)
        let planned = text.spoken(plan.plannedDistance, in: plan.totalsUnit)
        let distances =
            plan.delta == .zero
            ? [actual] : [String(localized: "saved.actual \(actual)"), String(localized: "card.planned \(planned)")]
        return [
            String(localized: "pool.chip.spoken \(text.spoken(plan.pool.length, in: plan.pool.unit))"),
            String(localized: "unit.length \(plan.totalLengths)"),
        ] + distances + [String(localized: "spoken.endsAt \(WallText.spoken(plan.finishWall))")]
    }

    /// The parts as one label.
    static func label(_ parts: [String]) -> String { parts.joined(separator: ", ") }
}
