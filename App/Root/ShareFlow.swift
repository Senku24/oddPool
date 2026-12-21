import SwiftUI

extension View {
    /// Shares the requested workout as a picture, first confirming changed reps (app.md §04).
    func shareFlow(request: Binding<SavedPlan?>) -> some View { modifier(ShareFlow(request: request)) }
}

private struct ShareFlow: ViewModifier {
    @Binding var request: SavedPlan?

    @State private var planToConfirm: SavedPlan?
    @State private var planToShare: SavedPlan?
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .onChange(of: request) { _, plan in
                guard let plan else { return }
                request = nil
                if plan.repChanges.isEmpty { planToShare = plan } else { planToConfirm = plan }
            }
            .alert("share.confirm.title", isPresented: isConfirming, presenting: planToConfirm) { plan in
                Button("action.cancel", role: .cancel) {}
                Button("share.title") { planToShare = plan }
            } message: { plan in
                let rest = String(localized: "share.confirm.rest")
                Text("\(RepChangeText.message(for: plan.repChanges, locale: locale))\n\(rest)")
            }
            .sheet(item: $planToShare) { ShareSheet(plan: $0) }
    }

    private var isConfirming: Binding<Bool> {
        Binding(get: { planToConfirm != nil }, set: { if !$0 { planToConfirm = nil } })
    }
}
