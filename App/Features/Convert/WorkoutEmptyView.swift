import SwiftUI

/// No sets yet: add one or load the five-set sample.
struct WorkoutEmptyView: View {
    let onAdd: () -> Void
    let onSample: () -> Void

    var body: some View {
        EmptyPanel(pose: .idle, title: "workout.empty.title", message: "workout.empty.body") {
            Button("action.addSet", systemImage: "plus", action: onAdd).buttonStyle(ComicButtonStyle())
            Button("workout.empty.action", action: onSample).buttonStyle(ComicButtonStyle(kind: .secondary))
        }
    }
}
