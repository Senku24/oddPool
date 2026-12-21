import SwiftUI
import WidgetKit

/// Widget extension entry point (app.md §07). The pinned plan and the workout Live Activity.
@main
struct OddPoolWidgetsBundle: WidgetBundle {
    var body: some Widget {
        PinnedPlanWidget()
        WorkoutActivityWidget()
    }
}
