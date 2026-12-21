import OddPoolCore
import SwiftUI
import WidgetKit

/// The Home Screen widget's face (design.md §13): pool, total lengths and distance, Flip in the corner.
/// Extension-safe: the widget shows it, and the app previews it after a pin.
struct PinnedPlanSmallView: View {
    let snapshot: WidgetSnapshot

    @Environment(\.widgetRenderingMode) private var renderingMode

    private static let numeralSizes: [CGFloat] = [64, 54, 44, 34, 24]
    private static let flipSize: CGFloat = 48
    private static let gogglesWidth: CGFloat = 44

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            poolChip
            Spacer(minLength: 0)
            FittingNumeral(value: snapshot.totalLengths, sizes: Self.numeralSizes)
                .widgetAccentable()
            Text(PinnedPlanText.lengthsLabel(snapshot)).oddFont(.callout)
            Spacer(minLength: 0)
            Text(snapshot.totalDistanceDisplay)
                .oddFont(.callout)
                .minimumScaleFactor(0.5)
                .padding(.trailing, Self.flipSize)
        }
        .lineLimit(1)
        .foregroundStyle(Palette.text)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .overlay(alignment: .bottomTrailing) { mark }
        // The widget cannot grow, so its labels stop growing where they still fit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PinnedPlanText.spoken(snapshot))
    }

    private var isFullColor: Bool { renderingMode == .fullColor }

    private var poolChip: some View {
        Text("pool.chip \(snapshot.poolDisplay)")
            .oddFont(.caption)
            .foregroundStyle(isFullColor ? Palette.onFill : Palette.text)
            .padding(.horizontal, Space.rhythm)
            .frame(minHeight: Space.badgeHeight)
            .background(isFullColor ? Palette.action : .clear, in: .capsule)
            .overlay {
                Capsule().strokeBorder(isFullColor ? Palette.Brand.ink : Palette.text, lineWidth: Space.outlineThin)
            }
            .widgetAccentable()
    }

    /// A tinted Flip reads as a ghost, so other modes use the goggles.
    @ViewBuilder private var mark: some View {
        if isFullColor {
            FlipView(pose: .landing, facesLeft: true).frame(width: Self.flipSize, height: Self.flipSize)
        } else {
            GogglesMark(width: Self.gogglesWidth)
        }
    }
}

/// Paper or Night with one halftone corner.
struct PinnedPlanBackground: View {
    var body: some View {
        ZStack {
            Palette.canvas
            HalftoneCorners(style: .widget)
        }
    }
}
