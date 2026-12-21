import Foundation
import OddPoolCore
import SwiftUI

/// Why only Keep reps is offered (design.md §8, strings.md §13): the pool's length does not allow a
/// rep between half and 1.5 × the planned rep. Shown with the puzzled Flip.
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
                Text(message).oddFont(.callout)
            }
        }
        .foregroundStyle(Palette.text)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface()
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        returnAfterEachRep
            ? String(localized: "warning.matchImpossible.returnTitle")
            : String(localized: "warning.matchImpossible.title")
    }

    private var message: String {
        let planned = set.distancePerRep
        let low = text.short(Distance(ticks: planned.ticks / 2), in: set.unit)
        let high = text.short(Distance(ticks: planned.ticks + planned.ticks / 2), in: set.unit)
        if returnAfterEachRep {
            let step = text.short(Distance(ticks: pool.length.ticks * 2), in: pool.unit)
            return String(localized: "warning.matchImpossible.returnBody \(step) \(low) \(high)")
        }
        let length = text.short(pool.length, in: pool.unit)
        return String(localized: "warning.matchImpossible.body \(length) \(ratio) \(low) \(high)")
    }

    /// Pool length ÷ planned rep, to at most two decimals, computed in `Decimal` (never `Double`).
    private var ratio: String {
        let value = Decimal(pool.length.ticks) / Decimal(set.distancePerRep.ticks)
        return value.formatted(.number.precision(.fractionLength(0...2)).locale(text.locale))
    }
}
