import OddPoolCore

/// The words on one workout row. Every changed row says so, even when row errors cancel out in the
/// total (app.md §04).
struct WorkoutRowCopy: Equatable {
    /// The label, or "Set 2".
    let title: String
    /// "Was 8 × 50 m · 15 s rest" or "Unchanged · no rest".
    let detail: String
    /// "2 lengths each", or "10 lengths" for one rep.
    let lengths: String
    /// Numbers for the figure.
    let figure: StrategyCopy
    let finishWall: Wall
    /// "−80 m", "+30 s rest", "Review: over 10%", "Match can’t fit: kept reps".
    let badges: [String]
    /// "Set to Keep reps" when this row overrides the workout.
    let overrideBadge: String?
    let spokenSummary: String

    init(row: WorkoutRow, position: Int, result: ConvertedRow, text: DistanceText) {
        let converted = result.converted
        let source = row.set
        title = SetText.name(row.label, position: position)
        figure = StrategyCopy(converted: converted, text: text)
        // The rest as planned, so one planned rep has none.
        let seconds = SetText.restBetween(reps: source.reps, seconds: source.restSeconds)
        let rest = seconds == 0 ? String(localized: "workout.row.noRest") : SetText.rest(seconds: seconds)
        let changed = figure.repsChanged || figure.repDistanceChanged
        detail =
            changed
            ? String(localized: "workout.row.was \(PlanTitle.figure(source, text: text)) \(rest)")
            : String(localized: "workout.row.unchanged \(rest)")
        let count = String(localized: "unit.length \(converted.lengthsPerRep)")
        lengths = converted.reps == 1 ? count : String(localized: "strategy.lengthsEach \(count)")
        finishWall = result.finishWall
        badges = Self.badges(converted, text: text)
        overrideBadge = source.strategyOverride.map {
            String(localized: "workout.override.badge \(StrategyCopy.title(for: $0))")
        }
        let planned = Self.spokenFigure(
            reps: source.reps, distance: source.distancePerRep, unit: source.unit, text: text)
        let now = Self.spokenFigure(
            reps: converted.reps, distance: converted.distancePerRep, unit: source.unit, text: text)
        let swim =
            changed
            ? String(localized: "spoken.row.changed \(planned) \(now)") : String(localized: "spoken.row.same \(now)")
        let ends = String(localized: "spoken.endsAt \(WallText.spoken(result.finishWall))")
        spokenSummary =
            ([title, swim, SetText.spokenRest(seconds: seconds), lengths, ends]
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

    private static func spokenFigure(reps: Int, distance: Distance, unit: LengthUnit, text: DistanceText) -> String {
        String(localized: "spoken.times \(reps) \(text.spoken(distance, in: unit))")
    }
}
