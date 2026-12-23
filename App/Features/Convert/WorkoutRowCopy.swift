import OddPoolCore

/// The words on one set of the workout. Every changed one says so, even when the changes cancel out in
/// the total (app.md §04).
struct WorkoutRowCopy: Equatable {
    /// The name, or "Set 2".
    let title: String
    /// "Was 8 × 50 m · 15 s rest", or the rest alone when nothing changed.
    let detail: String
    /// The figure, its lengths and every change.
    let figure: StrategyCopy
    let finishWall: Wall
    /// "Keep sets here" when this set overrides the workout, and "Distance won’t fit" when the
    /// workout's choice did not work for it.
    let overrideBadge: String?
    let spokenSummary: String

    init(row: WorkoutRow, position: Int, result: ConvertedRow, pool: Pool, text: DistanceText) {
        let converted = result.converted
        let source = row.set
        title = SetText.name(row.label, position: position)
        figure = StrategyCopy(
            converted: converted, pool: pool, startingAt: result.startWall, isInWorkout: true, text: text)
        // The rest as planned, so a single planned set has none.
        let seconds = SetText.restBetween(reps: source.reps, seconds: source.restSeconds)
        let rest = SetText.rest(seconds: seconds)
        detail =
            figure.isChanged
            ? String(localized: "workout.row.was \(PlanTitle.figure(source, text: text)) \(rest)") : rest
        finishWall = result.finishWall
        overrideBadge =
            converted.usedFallback
            ? String(localized: "workout.row.matchCantFit")
            : source.strategyOverride.map {
                String(localized: "workout.override.badge \(StrategyCopy.title(for: $0))")
            }
        let now = StrategyCopy.spokenSwim(converted, pool: pool, text: text)
        let planned = String(
            localized: "spoken.times \(source.reps) \(text.spoken(source.distancePerRep, in: source.unit))")
        spokenSummary =
            [
                title, figure.isChanged ? String(localized: "spoken.row.changed \(planned) \(now)") : now,
                SetText.spokenRest(seconds: seconds),
                String(localized: "spoken.endsAt \(WallText.spoken(result.finishWall))"), overrideBadge,
            ].compactMap { $0 }.joined(separator: ", ") + Self.spokenChanges(converted, text: text)
    }

    private static func spokenChanges(_ converted: ConvertedSet, text: DistanceText) -> String {
        let changes = StrategyCopy.changes(converted, isInWorkout: true, text: text, isSpoken: true)
        return changes.isEmpty ? "" : ", \(changes.joined(separator: ", "))"
    }
}
