import SwiftUI

/// Swim and Share for whichever mode is showing.
///
/// A view of its own because it reads the rows and the saved plans: only the bar redraws when they
/// change, not the screen around the workout list.
struct ConvertBottomBar: View {
    let app: AppModel
    let text: DistanceText

    @State private var shareRequest: SavedPlan?

    var body: some View {
        // The empty workout has its own buttons.
        if app.convert.mode == .quick || !app.convert.workout.rows.isEmpty {
            ConvertActions(
                isReady: app.canSave, onSwim: { app.openShownWorkout(text: text) },
                onShare: { shareRequest = app.workoutToSwim(text: text) }
            )
            .shareFlow(request: $shareRequest)
        }
    }
}
