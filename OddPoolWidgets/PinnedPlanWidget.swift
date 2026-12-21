import SwiftUI
import WidgetKit

/// The pinned-plan widget. Until P7 it always shows the "No plan pinned" empty state.
struct PinnedPlanWidget: Widget {
    private let kind = "PinnedPlanWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PinnedPlanProvider()) { _ in
            PinnedPlanEmptyView()
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("widget.gallery.name")
        .description("widget.gallery.description")
        .supportedFamilies([.systemSmall, .accessoryRectangular, .accessoryCircular])
    }
}
