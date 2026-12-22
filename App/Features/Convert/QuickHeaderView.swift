import OddPoolCore
import SwiftUI

/// Pool chip, SAMPLE sticker and the set as written ("8 × 50 m", "Freestyle · 15 s rest").
struct QuickHeaderView: View {
    let model: QuickConvertModel
    let text: DistanceText
    let onEdit: () -> Void
    let onPool: () -> Void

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
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Space.rhythm) {
                            figure
                            Spacer(minLength: 0)
                            editChip
                        }
                        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                            figure
                            editChip
                        }
                    }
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

    private var figure: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
            Text(
                verbatim:
                    "\(model.set.reps.formatted(.number.locale(text.locale))) × \(text.number(model.set.distancePerRep, in: model.set.unit))"
            )
            .oddFont(.hero)
            Text(DistanceText.shortUnit(model.set.unit)).oddFont(.heading)
        }
        .foregroundStyle(Palette.text)
    }

    /// Shows that the figure is a button; the whole block is the target.
    private var editChip: some View {
        Label("convert.set.edit", systemImage: "pencil")
            .oddFont(.callout)
            .foregroundStyle(Palette.text)
            .padding(.horizontal, Space.gutter)
            .frame(minHeight: Space.chipHeight)
            .comicSurface(cornerRadius: Space.chipHeight / 2)
            .fixedSize()
            .padding(.trailing, Space.shadow)
    }

    private var poolMenu: some View {
        PoolChipButton(pool: model.pool, text: text, action: onPool)
    }

    @ViewBuilder private var sampleSticker: some View {
        if model.isSample {
            Sticker(text: String(localized: "convert.sample.sticker"))
                .accessibilityLabel(Text("convert.sample.spoken"))
        }
    }

    private var restSeconds: Int {
        SetText.restBetween(reps: model.set.reps, seconds: model.set.restSeconds)
    }

    /// "Freestyle · 15 s rest", or the rest alone without a label.
    private var subtitle: String {
        [model.row.label, SetText.rest(seconds: restSeconds)].compactMap { $0 }.joined(separator: " · ")
    }

    private var spokenSet: String {
        let distance = text.spoken(model.set.distancePerRep, in: model.set.unit)
        let times = String(localized: "spoken.times \(model.set.reps) \(distance)")
        return [times, model.row.label, SetText.spokenRest(seconds: restSeconds)].compactMap { $0 }.joined(
            separator: ", ")
    }
}
