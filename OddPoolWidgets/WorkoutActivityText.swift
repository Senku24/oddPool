import Foundation
import OddPoolCore

/// The Live Activity's sentences (strings.md §12A).
enum WorkoutActivityText {
    typealias CurrentSet = WorkoutActivityAttributes.CurrentSet

    /// "10 × 40", or "200" for a single swim. The unit is drawn smaller.
    static func figure(_ set: CurrentSet) -> String {
        set.reps == 1 ? set.distance : "\(set.reps.formatted()) × \(set.distance)"
    }

    /// "2 lengths each · 15 s rest".
    static func each(_ set: CurrentSet) -> String {
        let count = String(localized: "unit.length \(set.lengthsPerRep)")
        let lengths = set.reps == 1 ? count : String(localized: "live.each \(count)")
        return "\(lengths) · \(rest(set))"
    }

    private static func rest(_ set: CurrentSet) -> String {
        set.restSeconds > 0 ? String(localized: "live.rest \(set.restSeconds)") : String(localized: "live.rest.none")
    }

    static func endsAt(_ wall: Wall) -> String {
        wall == .start ? String(localized: "live.endsAt.start") : String(localized: "live.endsAt.far")
    }

    static func next(_ set: CurrentSet) -> String {
        guard let next = set.next else { return String(localized: "live.lastSet") }
        return String(localized: "live.next \(next)")
    }

    /// "Set 2 of 5, Free. 10 times 40 metres, 2 lengths each. Ends at the start wall."
    static func spoken(_ attributes: WorkoutActivityAttributes, _ set: CurrentSet) -> String {
        let count = String(localized: "live.spoken.set \(set.number) \(attributes.setCount)")
        let swim =
            set.reps == 1
            ? set.spokenDistance : String(localized: "live.spoken.times \(set.reps) \(set.spokenDistance)")
        let ends =
            set.finishWall == .start
            ? String(localized: "live.spoken.endsAt.start") : String(localized: "live.spoken.endsAt.far")
        return "\(count), \(set.name). \(swim), \(each(set)). \(ends)"
    }
}
