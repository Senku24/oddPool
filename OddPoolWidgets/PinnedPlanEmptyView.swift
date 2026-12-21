import SwiftUI
import WidgetKit

/// Empty state from design.md §13: "No plan pinned" with a family-specific prompt.
struct PinnedPlanEmptyView: View {
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            Text("widget.circular.empty")
                .font(.caption2)
                .multilineTextAlignment(.center)
        case .accessoryRectangular:
            VStack(alignment: .leading) {
                Text("widget.empty.title").font(.headline)
                Text("widget.empty.rect").font(.caption)
            }
        default:
            VStack(alignment: .leading, spacing: 4) {
                Text("widget.empty.title").font(.headline)
                Text("widget.empty.small").font(.caption)
            }
        }
    }
}
