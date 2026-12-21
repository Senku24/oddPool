import SwiftUI
import WidgetKit

/// Nothing pinned (design.md §13): says so, and how to change it.
struct PinnedPlanEmptyView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    private static let flipSize: CGFloat = 64

    var body: some View {
        content
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("widget.empty.spoken"))
    }

    @ViewBuilder private var content: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    GogglesMark(width: 22)
                    Text("widget.circular.empty.title").font(.system(size: 18, weight: .black, design: .rounded))
                    Text("widget.circular.empty.body").font(.system(size: 10, weight: .bold, design: .rounded))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            }
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: Space.rhythm / 4) {
                HStack(spacing: Space.rhythm / 2) {
                    GogglesMark()
                    Text("widget.empty.title").font(.headline)
                }
                Text("widget.empty.rect").font(.caption)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
        default:
            VStack(spacing: Space.rhythm / 2) {
                if renderingMode == .fullColor {
                    FlipView(pose: .puzzled).frame(width: Self.flipSize, height: Self.flipSize)
                } else {
                    GogglesMark(width: Self.flipSize)
                }
                Text("widget.empty.title").oddFont(.callout)
                Text("widget.empty.small").oddFont(.caption).foregroundStyle(Palette.textSecondary)
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Palette.text)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
