import Foundation
import OddPoolCore

/// Builds the Live Activity's content from a Deck session.
enum WorkoutActivityContent {
    /// ActivityKit refuses content over 4 KB, and a refused update would leave an old set on the Lock
    /// Screen. Two names of this size fit even when every byte is escaped; the card has one line for each.
    private static let nameBytes = 120

    static func attributes(for plan: SavedPlan, text: DistanceText) -> WorkoutActivityAttributes {
        WorkoutActivityAttributes(
            workoutId: plan.id, setCount: plan.confirmedResults.count, totalLengths: plan.totalLengths,
            totalDistance: text.number(plan.actualDistance, in: plan.pool.unit),
            totalUnit: DistanceText.shortUnit(plan.pool.unit), pool: text.short(plan.pool.length, in: plan.pool.unit),
            finishWall: plan.finishWall)
    }

    static func state(for session: DeckSession, hidesSetNames: Bool, text: DistanceText)
        -> WorkoutActivityAttributes.ContentState
    {
        guard !session.isDone, let set = session.current else { return .init(current: nil) }
        let unit = set.poolUnit
        return .init(
            current: WorkoutActivityAttributes.CurrentSet(
                number: set.position, name: name(of: set, isHidden: hidesSetNames),
                reps: set.reps, distance: text.number(set.distancePerRep, in: unit),
                unit: DistanceText.shortUnit(unit), spokenDistance: text.spoken(set.distancePerRep, in: unit),
                lengthsPerRep: set.lengthsPerRep, restSeconds: set.restSeconds, startWall: set.startWall,
                finishWall: set.finishWall, lengthsDone: set.lengthsBefore,
                next: session.next.map { next in
                    let figure = SetText.figure(
                        reps: next.reps, distance: next.distancePerRep, unit: next.poolUnit, text: text)
                    return "\(name(of: next, isHidden: hidesSetNames)) \(figure)"
                }))
    }

    /// "Free", "Set 2" while names are hidden, or the start of a very long name and "…".
    private static func name(of set: PlanSet, isHidden: Bool) -> String {
        let name = SetText.name(isHidden ? nil : set.label, position: set.position)
        guard name.utf8.count > nameBytes else { return name }
        var bytes = 0
        let start = name.prefix { character in
            bytes += character.utf8.count
            return bytes <= nameBytes
        }
        return "\(start)…"
    }
}
