import OddPoolCore
import SwiftUI
import WidgetKit

/// Lock Screen, two lines: "20 m pool · 60 lengths" over "1,200 m · ends ← Start".
struct PinnedPlanRectangularView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 4) {
            // Drops words, never digits, when a long plan does not fit.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.rhythm / 2) {
                    GogglesMark()
                    Text("\(pool) · \(lengths)")
                }
                Text("\(pool) · \(lengths)")
                Text("\(pool) · \(lengths)").font(.footnote.bold())
                Text(lengths)
                FittingNumeral(value: snapshot.totalLengths, sizes: [17, 13, 10])
            }
            .font(.subheadline.bold())
            .widgetAccentable()
            ViewThatFits(in: .horizontal) {
                finish(Text("widget.rect.ends \(snapshot.totalDistanceDisplay)"))
                finish(Text(snapshot.totalDistanceDisplay))
                finish(Text(verbatim: ""))
            }
            .font(.subheadline)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PinnedPlanText.spoken(snapshot))
    }

    private var pool: String { String(localized: "pool.chip \(snapshot.poolDisplay)") }
    private var lengths: String { String(localized: "unit.length \(snapshot.totalLengths)") }

    private func finish(_ text: Text) -> some View {
        HStack(spacing: Space.rhythm / 2) {
            text
            if snapshot.finishWall == .start { Image(systemName: "arrow.left").imageScale(.small) }
            Text(WallText.name(snapshot.finishWall))
            if snapshot.finishWall == .far { Image(systemName: "arrow.right").imageScale(.small) }
        }
    }
}

/// Lock Screen, round: the goggles over the total lengths.
struct PinnedPlanCircularView: View {
    let snapshot: WidgetSnapshot

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                GogglesMark(width: 22)
                FittingNumeral(value: snapshot.totalLengths, sizes: [24, 20, 16, 12, 9]).widgetAccentable()
                Text(PinnedPlanText.lengthsLabel(snapshot))
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.6)
            }
            .lineLimit(1)
            .padding(.horizontal, Space.rhythm / 2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PinnedPlanText.spoken(snapshot))
    }
}
