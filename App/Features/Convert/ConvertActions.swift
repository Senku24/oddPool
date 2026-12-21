import SwiftUI

/// "Add a set" and the primary action: Save plan, then Pin plan once this content is saved.
struct ConvertActions: View {
    let canAdd: Bool
    let canSave: Bool
    /// The saved plan holding exactly what is on screen.
    let savedPlan: SavedPlan?
    let pinnedPlanId: SavedPlan.ID?
    let onAdd: () -> Void
    let onSave: () -> Void
    let onPin: (SavedPlan) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            if !canAdd { Text("error.rows").oddFont(.caption).foregroundStyle(Palette.text) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.gutter) {
                    add.fixedSize(horizontal: true, vertical: false)
                    primary
                }
                VStack(spacing: Space.gutter) {
                    add
                    primary
                }
            }
        }
    }

    private var add: some View {
        Button("action.addSet", systemImage: "plus", action: onAdd)
            .buttonStyle(ComicButtonStyle(kind: .secondary))
            .disabled(!canAdd)
    }

    @ViewBuilder private var primary: some View {
        if let savedPlan {
            let isPinned = savedPlan.id == pinnedPlanId
            Button(isPinned ? "action.pinned" : "action.pinPlan") { onPin(savedPlan) }
                .buttonStyle(ComicButtonStyle())
                .disabled(isPinned)
        } else {
            Button("action.savePlan", action: onSave)
                .buttonStyle(ComicButtonStyle())
                .disabled(!canSave)
        }
    }
}
