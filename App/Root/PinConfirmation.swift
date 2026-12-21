import SwiftUI

extension View {
    /// Pins the requested plan, first confirming changed reps and then replacing another pinned plan
    /// (design.md §8 Pin, app.md §04).
    func pinConfirmation(request: Binding<SavedPlan?>, app: AppModel) -> some View {
        modifier(PinConfirmation(request: request, app: app))
    }
}

private struct PinConfirmation: ViewModifier {
    @Binding var request: SavedPlan?
    let app: AppModel

    @State private var repsToConfirm: SavedPlan?
    @State private var replacementToConfirm: SavedPlan?
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .onChange(of: request) { _, plan in
                guard let plan else { return }
                request = nil
                if plan.repChanges.isEmpty { confirmReplacement(plan) } else { repsToConfirm = plan }
            }
            .alert("workout.confirm.title", isPresented: isPresented($repsToConfirm), presenting: repsToConfirm) {
                plan in
                Button("workout.confirm.review", role: .cancel) {}
                Button("action.pinPlan") { confirmReplacement(plan) }
            } message: { plan in
                Text(RepChangeText.message(for: plan.repChanges, locale: locale))
            }
            .alert(
                "pin.replace.title", isPresented: isPresented($replacementToConfirm), presenting: replacementToConfirm
            ) { plan in
                Button("action.cancel", role: .cancel) {}
                Button("pin.replace.action") { app.pin(plan.id) }
            } message: { _ in
                Text("pin.replace.stays \(app.library.pinnedPlan?.title ?? "")")
            }
    }

    private func confirmReplacement(_ plan: SavedPlan) {
        if app.library.pinnedPlan == nil { app.pin(plan.id) } else { replacementToConfirm = plan }
    }

    private func isPresented(_ plan: Binding<SavedPlan?>) -> Binding<Bool> {
        Binding(get: { plan.wrappedValue != nil }, set: { if !$0 { plan.wrappedValue = nil } })
    }
}
