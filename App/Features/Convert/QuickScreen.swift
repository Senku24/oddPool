import SwiftUI

/// Quick mode: your sets, your pool, and how to swim them there. Each card is a button.
struct QuickScreen: View {
    let app: AppModel
    let text: DistanceText
    @Binding var sheet: ConvertSheet?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.margin) {
                if app.writeFailed { WriteFailedNotice(app: app) }
                SetCard(model: model, text: text) { sheet = .quickSet }
                PoolCard(model: model, text: text) { sheet = .pools }
                if !model.isBlank { answer }
                // Below this size the actions stay on screen, in ConvertScreen.
                if dynamicTypeSize.isAccessibilitySize { ConvertBottomBar(app: app, text: text, sheet: $sheet) }
            }
            .padding(.horizontal, Space.margin)
            // Room for the cards' shadow under the last one.
            .padding(.bottom, Space.margin)
        }
    }

    private var model: QuickConvertModel { app.convert.quick }

    @ViewBuilder private var answer: some View {
        if let error = model.conversionError {
            ConversionErrorNotice(error: error)
        } else if let result = model.result {
            StrategySection(model: model, result: result, text: text)
        }
        ReturnToggleRow(app: app)
    }
}
