import SwiftUI

/// The "…" menu on Convert: Save plan and New workout. Pinning is in Saved.
///
/// A view of its own, so only the menu redraws when the rows or the saved plans change.
struct ConvertMenu: View {
    let app: AppModel
    let text: DistanceText

    var body: some View {
        Menu("convert.menu", systemImage: "ellipsis") {
            if app.currentPlan == nil {
                Button("action.savePlan", systemImage: "bookmark") { app.savePlan(text: text) }
                    .disabled(!app.canSave)
            } else {
                Button("action.saved", systemImage: "checkmark") {}.disabled(true)
            }
            Button("action.newWorkout", systemImage: "square.and.pencil", action: app.newWorkout)
                .disabled(app.convert.mode == .workout && app.convert.workout.rows.isEmpty)
        }
    }
}
