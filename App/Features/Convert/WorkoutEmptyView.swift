import SwiftUI

/// Nothing planned yet: add the first set.
struct WorkoutEmptyView: View {
    let onAdd: () -> Void

    var body: some View {
        EmptyPanel(pose: .idle, title: "workout.empty.title", message: "workout.empty.body") {
            Button("action.addWorkout", systemImage: "plus", action: onAdd).buttonStyle(ComicButtonStyle())
        }
    }
}
