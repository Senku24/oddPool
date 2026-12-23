import SwiftUI

/// No sets yet: add the first ones.
struct WorkoutEmptyView: View {
    let onAdd: () -> Void

    var body: some View {
        EmptyPanel(pose: .idle, title: "workout.empty.title", message: "workout.empty.body") {
            Button("action.addSet", systemImage: "plus", action: onAdd).buttonStyle(ComicButtonStyle())
        }
    }
}
