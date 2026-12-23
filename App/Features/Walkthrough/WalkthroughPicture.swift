import OddPoolCore
import SwiftUI

/// The picture of one step, drawn with the app's own parts: 8 × 50 m in a 20 m pool. Decorative; the
/// step's text says the same.
struct WalkthroughPicture: View {
    let step: WalkthroughStep

    @Environment(\.locale) private var locale

    private static let flipSize: CGFloat = 120

    var body: some View {
        VStack(spacing: Space.gutter) {
            if step != .pool { FlipView(pose: pose).frame(width: Self.flipSize, height: Self.flipSize) }
            picture
        }
        // The pictures show sizes, not text to read; the words under them grow.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private var text: DistanceText { DistanceText(locale: locale) }

    private var pose: FlipPose {
        switch step {
        case .sets: .idle
        case .pool: .puzzled
        case .keep: .turn
        case .start: .pushOff
        }
    }

    @ViewBuilder private var picture: some View {
        switch step {
        case .sets:
            card { Text(figure(8, 50)).oddFont(.hero) }
        case .pool:
            card(fill: Palette.selected) {
                Text(metres(20)).oddFont(.title)
                if let pool = try? Pool(length: distance(20), unit: .metres) {
                    LaneView(
                        route: LaneRoute(distance: distance(50), pool: pool, startingAt: .start),
                        marker: metres(10))
                }
            }
        case .keep:
            HStack(spacing: Space.gutter) {
                choice(String(localized: "strategy.keep.count \(8)"), figure(8, 40))
                choice(String(localized: "strategy.match.exact \(metres(400))"), figure(10, 40))
            }
            .fixedSize(horizontal: false, vertical: true)
        case .start:
            card(fill: Palette.selected) {
                Text(figure(10, 40)).oddFont(.panelHero)
                Text("strategy.lengthsEach \(String(localized: "unit.length \(2)"))").oddFont(.heading)
            }
        }
    }

    /// The example's own numbers, all far inside the limits.
    private func distance(_ metres: Int64) -> Distance { (try? .whole(metres, .metres)) ?? .zero }

    private func metres(_ amount: Int64) -> String { text.short(distance(amount), in: .metres) }

    private func figure(_ sets: Int, _ amount: Int64) -> String {
        SetText.figure(reps: sets, distance: distance(amount), unit: .metres, text: text)
    }

    private func choice(_ title: String, _ figure: String) -> some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            Text(title).oddFont(.bodyStrong)
            Text(figure).oddFont(.heading)
        }
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .comicSurface()
    }

    private func card(fill: Color = Palette.surface, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(spacing: Space.rhythm, content: content)
            .foregroundStyle(fill == Palette.surface ? Palette.text : Palette.onFill)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(Space.margin)
            .frame(maxWidth: .infinity)
            .comicSurface(fill: fill)
    }
}
