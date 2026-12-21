import OddPoolCore
import SwiftUI
import WidgetKit

/// The workout Live Activity: Lock Screen and Dynamic Island (ADR 0004, design.md §14).
struct WorkoutActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            WorkoutLockScreenView(
                attributes: context.attributes, current: context.state.current, isStale: context.isStale
            )
            .activityBackgroundTint(Palette.canvas)
            .activitySystemActionForegroundColor(Palette.text)
            .widgetURL(link(context))
        } dynamicIsland: { context in
            let attributes = context.attributes
            let current = context.state.current
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    WorkoutNameLabel(current: current).padding(.leading, Space.rhythm / 2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    WorkoutCountLabel(attributes: attributes, current: current).padding(.trailing, Space.rhythm / 2)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    WorkoutExpandedView(attributes: attributes, current: current, isStale: context.isStale)
                }
            } compactLeading: {
                GogglesMark().foregroundStyle(Palette.Brand.water)
            } compactTrailing: {
                WorkoutCompactCount(attributes: attributes, current: current)
            } minimal: {
                WorkoutMinimalView(attributes: attributes, current: current)
            }
            .keylineTint(Palette.Brand.water)
            .widgetURL(link(context))
        }
    }

    private func link(_ context: ActivityViewContext<WorkoutActivityAttributes>) -> URL? {
        let id = context.attributes.workoutId
        return (context.state.current == nil ? WorkoutLink.summary(id) : .deck(id)).url
    }
}
