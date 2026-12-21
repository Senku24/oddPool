import WidgetKit

/// One timeline entry. Phase 7 adds the pinned-plan snapshot (plan.md §8.2).
struct PinnedPlanEntry: TimelineEntry {
    let date: Date
}
