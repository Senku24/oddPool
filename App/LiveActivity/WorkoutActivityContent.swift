import Foundation
import OddPoolCore

/// Builds the Live Activity's content from a Deck session.
enum WorkoutActivityContent {
    static func attributes(for plan: SavedPlan, text: DistanceText) -> WorkoutActivityAttributes {
        WorkoutActivityAttributes(
            workoutId: plan.id, setCount: plan.confirmedResults.count, totalLengths: plan.totalLengths,
            totalDistance: text.number(plan.actualDistance, in: plan.totalsUnit),
            totalUnit: DistanceText.shortUnit(plan.totalsUnit), pool: text.short(plan.pool.length, in: plan.pool.unit),
            finishWall: plan.finishWall)
    }

    static func state(for session: DeckSession, hidesSetNames: Bool, text: DistanceText)
        -> WorkoutActivityAttributes.ContentState
    {
        guard !session.isDone, let set = session.current else { return .init(current: nil) }
        let unit = set.source.unit
        return .init(
            current: WorkoutActivityAttributes.CurrentSet(
                number: set.position, name: SetText.name(hidesSetNames ? nil : set.label, position: set.position),
                reps: set.reps, distance: text.number(set.distancePerRep, in: unit),
                unit: DistanceText.shortUnit(unit), spokenDistance: text.spoken(set.distancePerRep, in: unit),
                lengthsPerRep: set.lengthsPerRep, restSeconds: set.source.restSeconds, startWall: set.startWall,
                finishWall: set.finishWall, lengthsDone: set.lengthsBefore,
                next: session.next.map { next in
                    let figure = SetText.figure(
                        reps: next.reps, distance: next.distancePerRep, unit: next.source.unit, text: text)
                    return "\(SetText.name(hidesSetNames ? nil : next.label, position: next.position)) \(figure)"
                }))
    }
}
