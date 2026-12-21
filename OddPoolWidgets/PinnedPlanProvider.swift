import OddPoolCore
import WidgetKit

/// Supplies a single entry with policy `.never`; the app reloads the widget when the pin changes.
struct PinnedPlanProvider: TimelineProvider {
    func placeholder(in context: Context) -> PinnedPlanEntry { .sample(date: .now) }

    /// The gallery shows the pinned plan, or the sample while nothing is pinned.
    func getSnapshot(in context: Context, completion: @escaping @Sendable (PinnedPlanEntry) -> Void) {
        let entry = current
        completion(context.isPreview && entry.snapshot == nil ? .sample(date: .now) : entry)
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<PinnedPlanEntry>) -> Void) {
        completion(Timeline(entries: [current], policy: .never))
    }

    private var current: PinnedPlanEntry {
        PinnedPlanEntry(date: .now, snapshot: WidgetSnapshotFile.read(WidgetSnapshotFile.url))
    }
}
