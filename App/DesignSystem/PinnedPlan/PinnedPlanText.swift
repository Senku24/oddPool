import Foundation
import OddPoolCore

/// The pinned plan in words for VoiceOver, with long units (strings.md, Accessibility).
enum PinnedPlanText {
    /// "lengths" under the number, or "length" for one.
    static func lengthsLabel(_ snapshot: WidgetSnapshot) -> String {
        snapshot.totalLengths == 1
            ? String(localized: "widget.small.length") : String(localized: "widget.small.lengths")
    }

    /// "Pinned plan. 60 lengths in a 20 metre pool, 1,200 metres, ends at the start wall."
    static func spoken(_ snapshot: WidgetSnapshot, text: DistanceText = DistanceText()) -> String {
        let lengths = String(localized: "unit.length \(snapshot.totalLengths)")
        let number = text.number(snapshot.poolLength, in: snapshot.poolUnit)
        // "a 20 metre pool" takes the singular unit.
        let pool =
            snapshot.poolUnit == .metres
            ? String(localized: "unit.metre.long.one \(number)") : String(localized: "unit.yard.long.one \(number)")
        let distance = text.spoken(snapshot.totalDistance, in: snapshot.poolUnit)
        return String(
            localized: "widget.spoken \(lengths) \(pool) \(distance) \(WallText.spoken(snapshot.finishWall))")
    }
}
