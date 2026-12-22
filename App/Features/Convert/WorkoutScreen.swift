import OddPoolCore
import SwiftUI

/// Workout mode: pool and strategy chips, the summary that stays on screen, and the sets.
/// A list, so hold-to-drag reordering is the system's own.
struct WorkoutScreen: View {
    let app: AppModel
    let text: DistanceText
    @Binding var sheet: ConvertSheet?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var dropCount = 0

    var body: some View {
        if model.rows.isEmpty {
            ScrollView {
                VStack(spacing: Space.margin) {
                    header.frame(maxWidth: .infinity, alignment: .leading)
                    WorkoutEmptyView(onAdd: { sheet = .newSet }, onSample: app.loadDemo)
                }
                .padding(.horizontal, Space.margin)
            }
        } else {
            list.safeAreaInset(edge: .top, spacing: 0) {
                if !dynamicTypeSize.isAccessibilitySize {
                    header.padding(.horizontal, Space.margin).padding(.bottom, Space.gutter)
                        .background { Palette.canvas.ignoresSafeArea() }
                }
            }
        }
    }

    private var model: WorkoutModel { app.convert.workout }

    private var list: some View {
        List {
            if dynamicTypeSize.isAccessibilitySize { Section { plain(header) } }
            Section {
                ForEach(WorkoutSlot.slots(for: model.rows, dropCount: dropCount)) { slot in
                    plain(cell(slot.row, index: slot.index))
                }
                .onMove { source, destination in
                    dropCount += 1
                    app.convert.editWorkout { $0.move(from: source, to: destination) }
                }
            }
            Section { plain(footer) }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 0)
    }

    private func plain(_ content: some View) -> some View {
        content
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(
                EdgeInsets(
                    top: Space.shadow, leading: Space.margin, bottom: Space.rhythm, trailing: Space.margin))
    }

    @ViewBuilder private var header: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            if app.writeFailed { WriteFailedNotice(app: app) }
            FlowLayout(spacing: Space.gutter) {
                PoolChipButton(pool: model.pool, text: text) { sheet = .pools }
                WorkoutStrategyMenu(strategy: model.strategy) { model.setStrategy($0) }
                if model.isSample {
                    Sticker(text: String(localized: "convert.sample.sticker"))
                        .accessibilityLabel(Text("convert.sample.spoken"))
                        .frame(minHeight: Space.hit)
                }
            }
            if let error = model.conversionError {
                ConversionErrorNotice(error: error)
            } else if let summary = model.summary {
                TotalsBar(
                    planned: summary.originalDistance, actual: summary.actualDistance, delta: summary.delta,
                    totalLengths: summary.totalLengths, finishWall: summary.finishWall,
                    plannedUnit: model.plannedUnit, poolUnit: model.pool.unit, text: text)
                ConvertHintView(app: app, hint: .wallsExplained)
            }
        }
    }

    @ViewBuilder private func cell(_ row: WorkoutRow, index: Int) -> some View {
        if let result = model.summary?.rows[safe: index] {
            Button {
                sheet = .row(row)
            } label: {
                WorkoutRowCell(
                    copy: WorkoutRowCopy(
                        row: row, position: index + 1, result: result, pool: model.pool, text: text))
            }
            .buttonStyle(PanelButtonStyle())
            .accessibilityHint(Text("workout.row.hint"))
            .accessibilityActions {
                if index > 0 { Button("a11y.moveUp") { move(row, by: -1) } }
                if index < model.rows.count - 1 { Button("a11y.moveDown") { move(row, by: 1) } }
                Button("editor.delete") { app.deleteRow(row.id) }
            }
        }
    }

    private func move(_ row: WorkoutRow, by offset: Int) {
        app.convert.editWorkout { $0.move(row.id, by: offset) }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            AddSetButton(app: app, sheet: $sheet)
            Text(model.rows.count == 1 ? "workout.oneRow.hint" : "workout.reorder.hint")
                .oddFont(.callout)
                .foregroundStyle(Palette.textSecondary)
                .frame(maxWidth: .infinity)
            ReturnToggleRow(app: app)
            // Below this size the actions stay on screen, in ConvertScreen.
            if dynamicTypeSize.isAccessibilitySize { ConvertBottomBar(app: app, text: text) }
        }
    }
}

extension Collection {
    /// The element at `index`, or `nil` when out of bounds.
    fileprivate subscript(safe index: Index) -> Element? { indices.contains(index) ? self[index] : nil }
}
