import SwiftUI

/// Quick mode: the set as written, the lane, both strategies and Return after each rep.
struct QuickScreen: View {
    let app: AppModel
    let text: DistanceText
    @Binding var sheet: ConvertSheet?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.gutter) {
                if app.writeFailed { WriteFailedNotice(app: app) }
                QuickHeaderView(
                    model: model, text: text, onEdit: { sheet = .quickSet }, onPool: { sheet = .pools })
                if let error = model.conversionError {
                    ConversionErrorNotice(error: error)
                } else {
                    if let lane = QuickLaneContent(model: model, text: text) {
                        LanePanel(
                            route: lane.route, title: lane.title, note: lane.note, detail: lane.detail,
                            marker: lane.marker, spokenLabel: lane.spokenLabel, animationID: model.resultRevision)
                    }
                    ConvertHintView(app: app, hint: .wallsExplained)
                    if let result = model.result {
                        StrategySection(model: model, result: result, text: text) {
                            ConvertHintView(app: app, hint: .makeItYours)
                        }
                    }
                }
                OpenDeckRow(app: app, text: text)
                ReturnToggleRow(app: app)
                // Below this size the actions stay on screen, in ConvertScreen.
                if dynamicTypeSize.isAccessibilitySize { ConvertBottomBar(app: app, text: text, sheet: $sheet) }
            }
            .padding(.horizontal, Space.margin)
            .padding(.bottom, Space.margin)
        }
    }

    private var model: QuickConvertModel { app.convert.quick }
}
