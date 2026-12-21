import SwiftUI
import WidgetKit

/// The pinned plan on the Home Screen and the Lock Screen (design.md §13).
struct PinnedPlanWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetSnapshotFile.widgetKind, provider: PinnedPlanProvider()) { entry in
            PinnedPlanWidgetView(entry: entry)
        }
        .configurationDisplayName("widget.gallery.name")
        .description("widget.gallery.description")
        .supportedFamilies([.systemSmall, .accessoryRectangular, .accessoryCircular])
    }
}

/// Picks the view for the family and state, and what a tap opens.
struct PinnedPlanWidgetView: View {
    let entry: PinnedPlanEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if let snapshot = entry.snapshot {
                switch family {
                case .accessoryCircular: PinnedPlanCircularView(snapshot: snapshot)
                case .accessoryRectangular: PinnedPlanRectangularView(snapshot: snapshot)
                default: PinnedPlanSmallView(snapshot: snapshot)
                }
            } else {
                PinnedPlanEmptyView()
            }
        }
        .containerBackground(for: .widget) { if family == .systemSmall { PinnedPlanBackground() } }
        .widgetURL(link.url)
    }

    private var link: WorkoutLink {
        guard let id = entry.snapshot?.planId else { return .saved }
        return family == .systemSmall ? .deck(id) : .summary(id)
    }
}
