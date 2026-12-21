import SwiftUI
import WidgetKit

/// Widget extension entry point (app.md §07). Phase 2 shell: the empty-state widget only.
@main
struct OddPoolWidgetsBundle: WidgetBundle {
    var body: some Widget {
        PinnedPlanWidget()
    }
}
