import OddPoolCore
import SwiftUI

/// "Your pace" on Water: per 100 m or yd, and per length of the pool in the chip.
struct PaceResultPanel: View {
    let perHundred: PaceResult
    let perLength: PaceResult
    let unit: LengthUnit
    let pool: Pool
    let text: DistanceText
    let onPool: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.gutter) {
            Text("pace.result.title").oddFont(.bodyStrong).accessibilityAddTraits(.isHeader)
            let hundred = perHundred.reference
            row(
                perHundred, size: .hero, caption: String(localized: "pace.per \(text.short(hundred, in: unit))"),
                spoken: String(localized: "pace.per \(text.spoken(hundred, in: unit))"))
            Rectangle().fill(Palette.onFill.opacity(Self.ruleOpacity)).frame(height: 1).accessibilityHidden(true)
            FlowLayout(spacing: Space.rhythm) {
                row(
                    perLength, size: .panelHero, caption: String(localized: "pace.perLength"),
                    spoken: String(localized: "spoken.pace.perLength"))
                PoolChipButton(pool: pool, text: text, hint: "pace.pool.hint", action: onPool)
            }
            Text("pace.steady").oddFont(.callout)
        }
        .foregroundStyle(Palette.onFill)
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .comicSurface(fill: Palette.selected)
    }

    private static let ruleOpacity = 0.25

    private func row(_ pace: PaceResult, size: OddFont, caption: String, spoken: String) -> some View {
        let format = PaceText(locale: text.locale)
        return HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
            Text(format.short(pace)).oddFont(size)
            Text(caption).oddFont(.bodyStrong)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(format.spoken(pace)) \(spoken)")
    }
}
