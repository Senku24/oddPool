import OddPoolCore
import SwiftUI

/// The Convert tab, Quick mode (P4-04): pool, the set as written, the lane, and both strategies.
/// Workout mode, Save and Add a set arrive with persistence in Phase 5.
struct ConvertScreen: View {
    @Bindable var model: QuickConvertModel
    @Binding var isShowingSettings: Bool

    @State private var isEditingSet = false
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.gutter) {
                    QuickHeaderView(model: model, text: text) { isEditingSet = true }
                    if let error = model.conversionError {
                        ConversionErrorNotice(error: error)
                    } else {
                        if let lane = QuickLaneContent(model: model, text: text) {
                            LanePanel(content: lane, animationID: model.resultRevision)
                        }
                        if let result = model.result {
                            StrategySection(model: model, result: result, text: text)
                        }
                    }
                    ReturnToggleRow(
                        isOn: Binding(get: { model.returnAfterEachRep }, set: { model.setReturnAfterEachRep($0) }))
                }
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.margin)
            }
            .background { ScreenBackground() }
            .navigationTitle("tab.convert")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Label("settings.title", systemImage: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $isEditingSet) {
                QuickSetEditor(set: model.set, locale: locale) { model.update(set: $0) }
            }
        }
    }

    private var text: DistanceText { DistanceText(locale: locale) }
}

#Preview("Sample") {
    if let model = try? QuickConvertModel.sample() {
        ConvertScreen(model: model, isShowingSettings: .constant(false))
    }
}
