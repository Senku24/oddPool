import OddPoolCore
import SwiftUI

/// "Your pool": its length, the lane, and the one line about where a swim ends. The whole card opens
/// the pools.
struct PoolCard: View {
    let model: QuickConvertModel
    let text: DistanceText
    let onPick: () -> Void

    var body: some View {
        Button(action: onPick) {
            VStack(alignment: .leading, spacing: Space.rhythm) {
                CardHeader(title: "convert.pool.title", action: "action.change", icon: "arrow.left.arrow.right")
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: Space.gutter) {
                        length
                        Spacer(minLength: 0)
                        line.lineLimit(1).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                        length
                        line
                    }
                }
                if let lane {
                    LaneView(route: lane.route, marker: lane.marker, animationID: model.resultRevision)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(Space.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // On Water, like every pool in the app.
        .buttonStyle(PanelButtonStyle(isSelected: true))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(Text("pool.chip.hint"))
        .accessibilityAddTraits(.isButton)
    }

    private var lane: PoolLane? { PoolLane(model: model, text: text) }

    private var length: some View {
        Text(text.short(model.pool.length, in: model.pool.unit)).oddFont(.panelHero).fixedSize()
    }

    /// Where the swim ends, said once on this screen.
    @ViewBuilder private var line: some View {
        if let lane { Text(lane.line).oddFont(.callout) }
    }

    private var spoken: String {
        let pool = "\(String(localized: "convert.pool.title")). \(text.spoken(model.pool.length, in: model.pool.unit))"
        return [pool, lane?.spoken].compactMap { $0 }.joined(separator: ". ")
    }
}
