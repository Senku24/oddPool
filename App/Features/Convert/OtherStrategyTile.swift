import SwiftUI

/// The strategy not picked, as a one-line tile with a ⇄ to switch (design.md §5).
struct OtherStrategyTile: View {
    let copy: StrategyCopy
    let onSwitch: () -> Void

    var body: some View {
        Button(action: onSwitch) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(copy.title).oddFont(.bodyStrong)
                    Spacer(minLength: Space.rhythm)
                    Text(summary).oddFont(.callout)
                    Image(systemName: "arrow.left.arrow.right")
                }
                HStack {
                    VStack(alignment: .leading) {
                        Text(copy.title).oddFont(.bodyStrong)
                        Text(summary).oddFont(.callout)
                    }
                    Spacer(minLength: Space.rhythm)
                    Image(systemName: "arrow.left.arrow.right")
                }
            }
            .padding(.horizontal, Space.gutter)
            .frame(maxWidth: .infinity, minHeight: Space.deckButton)
        }
        .buttonStyle(PanelButtonStyle())
        .accessibilityLabel(Text("strategy.switchTo \(copy.spokenSummary)"))
    }

    private var summary: String {
        "\(copy.repsText) × \(copy.repDistanceText)\u{00A0}\(copy.unitText) · \(copy.total)"
    }
}
