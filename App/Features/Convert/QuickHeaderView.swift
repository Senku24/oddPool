import OddPoolCore
import SwiftUI

/// Pool chip, SAMPLE sticker and the set as written ("8 × 50 m", "Freestyle · 15 s rest").
struct QuickHeaderView: View {
    let model: QuickConvertModel
    let text: DistanceText
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center) {
                    poolMenu
                    Spacer(minLength: Space.gutter)
                    sampleSticker
                }
                VStack(alignment: .leading, spacing: Space.gutter) {
                    poolMenu
                    sampleSticker
                }
            }
            Button(action: onEdit) {
                VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                    HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
                        Text(
                            verbatim:
                                "\(model.set.reps.formatted(.number.locale(text.locale))) × \(text.number(model.set.distancePerRep, in: model.set.unit))"
                        )
                        .oddFont(.hero)
                        Text(DistanceText.shortUnit(model.set.unit)).oddFont(.heading)
                    }
                    .foregroundStyle(Palette.text)
                    Text(subtitle).oddFont(.callout).foregroundStyle(Palette.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(spokenSet)
            .accessibilityHint(Text("convert.set.editHint"))
        }
    }

    private var poolMenu: some View {
        PoolMenu(pool: model.pool, text: text) { model.update(pool: $0) }
    }

    @ViewBuilder private var sampleSticker: some View {
        if model.isSample {
            Sticker(text: String(localized: "convert.sample.sticker"))
                .accessibilityLabel(Text("convert.sample.spoken"))
        }
    }

    private var restText: String {
        StrategyCopy.restText(seconds: model.set.restSeconds)
    }

    private var subtitle: String {
        model.isSample ? String(localized: "convert.sample.subtitle") : restText
    }

    private var spokenSet: String {
        let distance = text.spoken(model.set.distancePerRep, in: model.set.unit)
        let times = String(localized: "spoken.times \(model.set.reps) \(distance)")
        let rest = String(localized: "unit.second.long \(model.set.restSeconds)")
        return model.isSample
            ? String(localized: "spoken.set.sample \(times) \(rest)")
            : String(localized: "spoken.set \(times) \(rest)")
    }
}
