import SwiftUI

/// Add a set, Save and Pin for whichever mode is showing.
///
/// A view of its own because it reads the rows and the saved plans: only the bar redraws when they
/// change, not the screen around the workout list.
struct ConvertBottomBar: View {
    let app: AppModel
    let text: DistanceText
    @Binding var sheet: ConvertSheet?

    @State private var pinRequest: SavedPlan?

    var body: some View {
        // The empty workout has its own buttons.
        if convert.mode == .quick || !convert.workout.rows.isEmpty {
            ConvertActions(
                canAdd: !convert.workout.isFull, canSave: app.canSave, savedPlan: app.currentPlan,
                pinnedPlanId: app.library.pinnedPlanId, onAdd: addSet, onSave: { app.savePlan(text: text) },
                onPin: { pinRequest = $0 }
            )
            .pinConfirmation(request: $pinRequest, app: app)
        }
    }

    private var convert: ConvertModel { app.convert }

    private func addSet() {
        if convert.mode == .quick { convert.addQuickSetToWorkout() }
        if !convert.workout.isFull { sheet = .newSet }
    }
}
