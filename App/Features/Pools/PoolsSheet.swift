import OddPoolCore
import SwiftUI

/// Pick a pool: four presets, your own pools, or a new custom one (design.md §8).
/// Nothing changes until the check mark.
struct PoolsSheet: View {
    let app: AppModel
    /// What picking a pool changes on the screen that asked.
    let note: LocalizedStringKey
    let onPick: (Pool) -> Void

    @State private var selection: Pool
    @State private var poolToDelete: StoredPool?
    @State private var path = NavigationPath()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Starts on the pool in use; the choice stays here until confirmed.
    init(app: AppModel, selection: Pool, note: LocalizedStringKey, onPick: @escaping (Pool) -> Void) {
        self.app = app
        self.note = note
        self.onPick = onPick
        _selection = State(initialValue: selection)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.gutter) {
                    heading("pools.common")
                    LazyVGrid(columns: columns, spacing: Space.gutter) {
                        ForEach(PoolPresets.all, id: \.self) { pool in
                            Button {
                                selection = pool
                            } label: {
                                presetLabel(pool)
                            }
                            .buttonStyle(PanelButtonStyle(isSelected: selection == pool))
                            .accessibilityLabel(text.spoken(pool.length, in: pool.unit))
                            .accessibilityAddTraits(selection == pool ? .isSelected : [])
                        }
                    }
                    if !app.library.pools.isEmpty { customPools }
                    NavigationLink(value: Route.custom) {
                        Label("pools.addCustom", systemImage: "plus")
                    }
                    .buttonStyle(ComicButtonStyle(kind: .secondary))
                    Text(note).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                }
                .padding(Space.margin)
            }
            .background(Palette.canvas)
            .paperTopBar(hasHalftone: false)
            .navigationTitle("pools.title")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Route.self) { _ in
                CustomPoolScreen(unit: app.preferences.defaultUnit) { pool, name in
                    selection = app.addPool(pool, name: name).pool
                    path = NavigationPath()
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("action.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("action.done") {
                        onPick(selection)
                        dismiss()
                    }
                }
            }
            .alert(
                "pools.delete.title \(poolToDelete.map(title) ?? "")",
                isPresented: Binding(get: { poolToDelete != nil }, set: { if !$0 { poolToDelete = nil } }),
                presenting: poolToDelete
            ) { pool in
                Button("action.cancel", role: .cancel) {}
                Button("pools.delete", role: .destructive) { app.deletePool(pool.id) }
            } message: { _ in
                Text("pools.delete.body")
            }
        }
    }

    private enum Route: Hashable { case custom }

    private var text: DistanceText { DistanceText(locale: locale) }

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: Space.gutter), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2)
    }

    private func heading(_ title: LocalizedStringKey) -> some View {
        Text(title).oddFont(.callout).foregroundStyle(Palette.textSecondary).accessibilityAddTraits(.isHeader)
    }

    private func presetLabel(_ pool: Pool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm / 2) {
            Text(text.number(pool.length, in: pool.unit)).oddFont(.panelHero)
            Text(DistanceText.shortUnit(pool.unit)).oddFont(.bodyStrong)
            Spacer(minLength: 0)
            if selection == pool { Image(systemName: "checkmark.circle.fill").imageScale(.large) }
        }
        .padding(Space.gutter)
    }

    @ViewBuilder private var customPools: some View {
        heading("pools.yours")
        ForEach(app.library.pools) { stored in
            HStack(spacing: Space.gutter) {
                Button {
                    selection = stored.pool
                } label: {
                    HStack {
                        Text(title(stored)).oddFont(.bodyStrong)
                        Spacer(minLength: Space.rhythm)
                        if stored.name != nil {
                            Text(text.short(stored.pool.length, in: stored.pool.unit)).oddFont(.callout)
                        }
                        if selection == stored.pool { Image(systemName: "checkmark.circle.fill") }
                    }
                    .padding(.horizontal, Space.gutter)
                    .frame(minHeight: Space.deckButton)
                }
                .buttonStyle(PanelButtonStyle(isSelected: selection == stored.pool))
                .accessibilityLabel(spoken(stored))
                .accessibilityAddTraits(selection == stored.pool ? .isSelected : [])
                Button {
                    poolToDelete = stored
                } label: {
                    // Inside the label, so the whole frame takes the tap.
                    Label("pools.delete.label \(title(stored))", systemImage: "trash")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Palette.text)
                        .frame(minWidth: Space.hit, minHeight: Space.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("pools.delete.label \(spokenTitle(stored))"))
            }
        }
        Text("pools.deleted.footer").oddFont(.callout).foregroundStyle(Palette.textSecondary)
    }

    private func title(_ stored: StoredPool) -> String {
        stored.name ?? text.short(stored.pool.length, in: stored.pool.unit)
    }

    private func spokenTitle(_ stored: StoredPool) -> String {
        stored.name ?? text.spoken(stored.pool.length, in: stored.pool.unit)
    }

    /// "Lido, 33⅓ metres", or only the length of a pool without a name.
    private func spoken(_ stored: StoredPool) -> String {
        [stored.name, text.spoken(stored.pool.length, in: stored.pool.unit)].compactMap { $0 }
            .joined(separator: ", ")
    }
}
