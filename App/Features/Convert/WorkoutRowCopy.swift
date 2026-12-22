import OddPoolCore

/// The words on one workout row. Every changed row says so, even when row errors cancel out in the
/// total (app.md §04).
struct WorkoutRowCopy: Equatable {
    /// The label, or "Set 2".
    let title: String
    /// "Was 8 × 50 m · 15 s rest" or "Unchanged · no rest".
    let detail: String
    /// "40 m each", or "200 m" for one rep.
    let distance: String
    /// Numbers for the figure.
    let figure: StrategyCopy
    let finishWall: Wall
    /// "−80 m", "Total rest +30 s", "Change over 10%", "Can’t match: swim count kept".
    let badges: [String]
    /// "This set: Keep swim count" when this row overrides the workout.
    let overrideBadge: String?
    let spokenSummary: String

    init(row: WorkoutRow, position: Int, result: ConvertedRow, pool: Pool, text: DistanceText) {
        let converted = result.converted
        let source = row.set
        title = SetText.name(row.label, position: position)
        figure = StrategyCopy(converted: converted, pool: pool, startingAt: result.startWall, text: text)
        // The rest as planned, so one planned rep has none.
        let seconds = SetText.restBetween(reps: source.reps, seconds: source.restSeconds)
        let rest = seconds == 0 ? String(localized: "workout.row.noRest") : SetText.rest(seconds: seconds)
        let changed = figure.repsChanged || figure.lengthsChanged
        detail =
            changed
            ? String(localized: "workout.row.was \(PlanTitle.figure(source, text: text)) \(rest)")
            : String(localized: "workout.row.unchanged \(rest)")
        distance = figure.distanceEach
        finishWall = result.finishWall
        badges = Self.badges(converted, text: text)
        overrideBadge = source.strategyOverride.map {
            String(localized: "workout.override.badge \(StrategyCopy.title(for: $0))")
        }
        let planned = String(
            localized: "spoken.times \(source.reps) \(text.spoken(source.distancePerRep, in: source.unit))")
        let now = StrategyCopy.spokenSwim(converted, pool: pool, text: text)
        let swim =
            changed
            ? String(localized: "spoken.row.changed \(planned) \(now)") : String(localized: "spoken.row.same \(now)")
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(result.finishWall))")
        spokenSummary =
            ([title, swim, SetText.spokenRest(seconds: seconds), ends]
            + Self.badges(converted, text: text, isSpoken: true) + [overrideBadge].compactMap { $0 })
            .joined(separator: ", ")
    }

    /// Long units when `isSpoken`.
    private static func badges(_ converted: ConvertedSet, text: DistanceText, isSpoken: Bool = false) -> [String] {
        var badges: [String] = []
        if converted.delta != .zero {
            let unit = converted.source.unit
            badges.append(
                isSpoken
                    ? SetText.spokenDifference(converted.delta, unit: unit, text: text)
                    : text.short(converted.delta, in: unit, signed: true))
        }
        for warning in converted.warnings {
            switch warning {
            case .aggregateRestChanged(let from, let to):
                badges.append(
                    isSpoken
                        ? SetText.spokenRestChange(seconds: to - from)
                        : String(localized: "workout.row.restDelta \(SetText.signedSeconds(to - from))"))
            case .largeChange: badges.append(String(localized: "badge.review"))
            case .matchDistanceUnavailable: badges.append(String(localized: "workout.row.matchCantFit"))
            case .repsChanged, .repDistanceChanged: break  // Shown in the figure itself.
            }
        }
        return badges
    }
}
