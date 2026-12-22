import OddPoolCore
import SwiftUI

/// Converts a saved plan's original sets for another pool and saves that as a new plan.
struct CopyForPoolSheet: View {
    let app: AppModel
    let plan: SavedPlan

    @State private var pool: Pool?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.gutter) {
                    heading("saved.copy.original")
                    RecentPlanRow(plan: plan, text: text).foregroundStyle(Palette.text).comicSurface()
                    heading("saved.copy.newPool")
                    FlowLayout(spacing: Space.gutter) {
                        ForEach(pools, id: \.self) { option in
                            Button(text.short(option.length, in: option.unit)) { pool = option }
                                .buttonStyle(ChipButtonStyle(fill: option == pool ? Palette.selected : Palette.surface))
                                .accessibilityLabel(text.spoken(option.length, in: option.unit))
                                .accessibilityAddTraits(option == pool ? .isSelected : [])
                        }
                    }
                    if let copy { result(copy) }
                }
                .padding(Space.margin)
            }
            .background(Palette.canvas)
            .navigationTitle("saved.copy.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("action.cancel") { dismiss() } }
            }
        }
    }

    private var text: DistanceText { DistanceText(locale: locale) }

    private var copy: SavedPlan? { pool.flatMap { app.copy(of: plan, for: $0, text: text) } }

    /// Presets and your pools, without repeats or the plan's own pool.
    private var pools: [Pool] {
        var seen: Set<Pool> = [plan.pool]
        return (PoolPresets.all + app.library.pools.map(\.pool)).filter { seen.insert($0).inserted }
    }

    private func heading(_ title: LocalizedStringKey) -> some View {
        Text(title).oddFont(.callout).foregroundStyle(Palette.textSecondary).accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private func result(_ copy: SavedPlan) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            Text(
                "saved.copy.inPool \(String(localized: "pool.chip \(text.short(copy.pool.length, in: copy.pool.unit))"))"
            )
            .oddFont(.bodyStrong)
            PlanTotals(plan: copy, text: text)
            if !copy.repChanges.isEmpty {
                Text(RepChangeText.message(for: copy.repChanges, locale: locale)).oddFont(.callout)
            }
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            PlanSpeech.label(
                PlanSpeech.totals(of: copy, text: text)
                    + (copy.repChanges.isEmpty ? [] : [RepChangeText.message(for: copy.repChanges, locale: locale)])))
        Text("saved.copy.note \(copy.title)").oddFont(.callout).foregroundStyle(Palette.text)
        Button("saved.copy.action") {
            app.saveCopy(copy)
            dismiss()
        }
        .buttonStyle(ComicButtonStyle())
    }
}
