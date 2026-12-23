import SwiftUI

extension View {
    /// Draws the picture of the requested workout and opens the system's share screen with it, nothing in
    /// between. The picture itself marks every changed set (ADR 0009).
    func shareFlow(request: Binding<SavedPlan?>) -> some View { modifier(ShareFlow(request: request)) }
}

private struct ShareFlow: ViewModifier {
    @Binding var request: SavedPlan?

    @State private var export: Export?
    @State private var hasFailed = false
    @Environment(\.locale) private var locale

    private struct Export: Identifiable {
        let id = UUID()
        let files: [URL]
    }

    func body(content: Content) -> some View {
        content
            .onChange(of: request) { _, plan in
                guard let plan else { return }
                request = nil
                share(plan)
            }
            .sheet(item: $export, onDismiss: { ShareCardRenderer.cleanUp() }) { export in
                ActivityView(files: export.files) { _ in self.export = nil }
                    .presentationDetents([.medium, .large])
                    .ignoresSafeArea()
            }
            .alert("share.failed.title", isPresented: $hasFailed) {
                Button("action.close", role: .cancel) {}
            } message: {
                Text("share.failed.body")
            }
    }

    private func share(_ plan: SavedPlan) {
        let card = ShareCard(plan: plan, text: DistanceText(locale: locale))
        guard let images = ShareCardRenderer.images(of: card), let files = try? ShareCardRenderer.write(images) else {
            hasFailed = true
            return
        }
        export = Export(files: files)
    }
}
