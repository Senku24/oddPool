import OddPoolCore
import WidgetKit

/// The pinned plan, or `nil` when nothing is pinned.
struct PinnedPlanEntry: TimelineEntry {
    let date: Date
    let snapshot: WidgetSnapshot?

    /// 60 lengths in a 20 m pool, for the widget gallery only.
    static func sample(date: Date) -> PinnedPlanEntry {
        let snapshot: WidgetSnapshot? = try? {
            let pool = try Pool(length: .whole(20, .metres), unit: .metres)
            let text = DistanceText()
            return WidgetSnapshot(
                planId: UUID(), totalLengths: 60, totalDistance: try .whole(1_200, .metres), finishWall: .start,
                pool: pool, formatter: text.formatter, unitLabel: DistanceText.shortUnit, generatedAt: date)
        }()
        return PinnedPlanEntry(date: date, snapshot: snapshot)
    }
}
