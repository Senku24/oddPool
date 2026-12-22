import OddPoolCore
import SwiftUI

/// The Convert tab: Quick and Workout modes, with Swim and Share at the bottom.
struct ConvertScreen<PoolsSheet: View>: View {
    let app: AppModel
    @Binding var isShowingSettings: Bool
    /// The Pools sheet, supplied by the root so features do not import each other.
    @ViewBuilder let poolsSheet: () -> PoolsSheet

    @State private var sheet: ConvertSheet?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        NavigationStack {
            Group {
                switch convert.mode {
                case .quick: QuickScreen(app: app, text: text, sheet: $sheet)
                case .workout: WorkoutScreen(app: app, text: text, sheet: $sheet)
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(spacing: Space.rhythm) {
                    ToastHost(app: app)
                    // At accessibility text sizes the actions scroll with the content instead of covering it.
                    if !dynamicTypeSize.isAccessibilitySize {
                        ConvertBottomBar(app: app, text: text)
                    }
                }
                .padding(.horizontal, Space.margin)
                .padding(.vertical, Space.gutter)
                // Solid, so scrolled content never shows through or between the buttons.
                .background { if !dynamicTypeSize.isAccessibilitySize { Palette.canvas.ignoresSafeArea() } }
            }
            .background { ScreenBackground() }
            .paperTopBar()
            .navigationTitle("tab.convert")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { ConvertMenu(app: app, text: text) }
                ToolbarItem(placement: .principal) { modePicker }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("settings.title", systemImage: "gearshape") { isShowingSettings = true }
                }
            }
            .sheet(item: $sheet) { content($0).deckCover(app: app) }
            .onChange(of: sheet == nil) { _, isClosed in app.isConvertSheetOpen = !isClosed }
        }
    }

    private var convert: ConvertModel { app.convert }
    private var text: DistanceText { DistanceText(locale: locale) }

    private var modePicker: some View {
        Picker("convert.mode", selection: Binding(get: { convert.mode }, set: { convert.setMode($0) })) {
            Text("convert.mode.quick").tag(ConvertDraft.Mode.quick)
            Text("convert.mode.workout").tag(ConvertDraft.Mode.workout)
        }
        .pickerStyle(.segmented)
        .fixedSize()
    }

    @ViewBuilder private func content(_ sheet: ConvertSheet) -> some View {
        switch sheet {
        case .pools:
            poolsSheet()
        case .quickSet:
            SetEditor(
                title: "editor.title", draft: SetDraft(row: convert.quick.row, locale: locale), context: .quick
            ) { label, set in convert.updateQuick(set: set, label: label) }
        case .newSet:
            SetEditor(
                title: "action.addSet",
                draft: SetDraft(
                    newSetIn: convert.workout.rows.last?.set.unit ?? app.preferences.defaultUnit, locale: locale),
                context: workoutContext(startWall: convert.workout.startWall(of: nil))
            ) { label, set in
                convert.editWorkout { $0.append(WorkoutRow(label: label, set: set)) }
            }
        case .row(let row):
            SetEditor(
                title: "editor.title", draft: SetDraft(row: row, locale: locale),
                context: workoutContext(startWall: convert.workout.startWall(of: row.id)),
                onSave: { label, set in
                    convert.editWorkout { $0.update(WorkoutRow(id: row.id, label: label, set: set)) }
                },
                onDuplicate: convert.workout.isFull
                    ? nil : { convert.editWorkout { $0.duplicate(row.id) } },
                onDelete: { app.deleteRow(row.id) })
        }
    }

    private func workoutContext(startWall: Wall) -> SetEditorContext {
        .workout(
            pool: convert.pool, strategy: convert.workout.strategy, returnAfterEachRep: convert.returnAfterEachRep,
            startWall: startWall)
    }
}
