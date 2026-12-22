import SwiftUI

/// "Add a set", below the sets. From Quick, the set shown there joins the workout first.
struct AddSetButton: View {
    let app: AppModel
    @Binding var sheet: ConvertSheet?

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            Button("action.addSet", systemImage: "plus", action: addSet)
                .buttonStyle(ComicButtonStyle(kind: .secondary))
                .disabled(convert.workout.isFull)
            if convert.workout.isFull { Text("error.rows").oddFont(.caption).foregroundStyle(Palette.text) }
        }
    }

    private var convert: ConvertModel { app.convert }

    private func addSet() {
        if convert.mode == .quick { convert.addQuickSetToWorkout() }
        if !convert.workout.isFull { sheet = .newSet }
    }
}
