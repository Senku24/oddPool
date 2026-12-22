import SwiftUI

/// Shows the exact picture before it is shared (design.md §8).
struct ShareSheet: View {
    let plan: SavedPlan

    @State private var images: [CGImage] = []
    @State private var export: Export?
    @State private var hasFailed = false
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    private struct Export: Identifiable {
        let id = UUID()
        let files: [URL]
    }

    var body: some View {
        let card = ShareCard(plan: plan, text: DistanceText(locale: locale))
        NavigationStack {
            VStack(spacing: Space.gutter) {
                SharePreview(images: images, description: card.spoken)
                caption(pageCount: card.pages.count)
                Button("share.action", systemImage: "square.and.arrow.up", action: share)
                    .buttonStyle(ComicButtonStyle())
                    .disabled(images.isEmpty)
            }
            .padding(Space.margin)
            .background { ScreenBackground() }
            .paperTopBar()
            .navigationTitle("share.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.close", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .task {
            if let drawn = ShareCardRenderer.images(of: card) { images = drawn } else { hasFailed = true }
        }
        .sheet(item: $export, onDismiss: { ShareCardRenderer.cleanUp() }) { export in
            ActivityView(files: export.files) { completed in
                self.export = nil
                if completed { dismiss() }
            }
            .presentationDetents([.medium, .large])
            .ignoresSafeArea()
        }
        .alert("share.failed.title", isPresented: $hasFailed) {
            Button("action.close", role: .cancel) {}
        } message: {
            Text("share.failed.body")
        }
    }

    private func caption(pageCount: Int) -> some View {
        VStack(spacing: Space.rhythm / 2) {
            Text(
                pageCount == 1
                    ? String(localized: "share.pages \(pageCount)")
                    : "\(String(localized: "share.pages \(pageCount)")) · \(String(localized: "share.split"))"
            )
            Text("share.private")
        }
        .oddFont(.caption)
        .foregroundStyle(Palette.textSecondary)
        .multilineTextAlignment(.center)
    }

    private func share() {
        do throws(ShareCardRenderer.ExportError) {
            export = Export(files: try ShareCardRenderer.write(images))
        } catch {
            hasFailed = true
        }
    }
}
