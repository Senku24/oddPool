import OddPoolCore
import SwiftUI

/// Why there is only one way (design.md §8): no number of whole lengths is between half and 1.5 × the
/// planned distance of one set. Shown with the puzzled Flip.
struct MatchUnavailableNotice: View {
    let set: SourceSet
    let pool: Pool
    let returnAfterEachRep: Bool
    let text: DistanceText

    var body: some View {
        HStack(alignment: .top, spacing: Space.gutter) {
            FlipView(pose: .puzzled).frame(width: Space.hit, height: Space.hit)
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                Text(title).oddFont(.bodyStrong)
                Text(message { text.short($0, in: $1) }).oddFont(.callout)
            }
        }
        .foregroundStyle(Palette.text)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title). \(message { text.spoken($0, in: $1) })")
    }

    private var title: String {
        returnAfterEachRep
            ? String(localized: "warning.matchImpossible.returnTitle")
            : String(localized: "warning.matchImpossible.title")
    }

    /// `format` writes a distance with short units on screen and long ones for VoiceOver.
    private func message(_ format: (Distance, LengthUnit) -> String) -> String {
        let planned = set.distancePerRep
        let low = format(Distance(ticks: planned.ticks / 2), set.unit)
        let high = format(Distance(ticks: planned.ticks + planned.ticks / 2), set.unit)
        if returnAfterEachRep {
            let step = format(Distance(ticks: pool.length.ticks * 2), pool.unit)
            return String(localized: "warning.matchImpossible.returnBody \(step) \(low) \(high)")
        }
        let length = format(pool.length, pool.unit)
        return String(localized: "warning.matchImpossible.body \(length) \(low) \(high)")
    }
}
