import OddPoolCore
import WidgetKit

/// Supplies a single entry with policy `.never`; the app reloads widgets when the pin changes.
struct PinnedPlanProvider: TimelineProvider {
    func placeholder(in context: Context) -> PinnedPlanEntry {
        PinnedPlanEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (PinnedPlanEntry) -> Void) {
        completion(PinnedPlanEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<PinnedPlanEntry>) -> Void) {
        completion(Timeline(entries: [PinnedPlanEntry(date: .now)], policy: .never))
    }
}
