import OddPoolCore
import SwiftUI

/// "Your sets": the set as written, or an invitation to enter one. The whole card opens the editor.
struct SetCard: View {
    let model: QuickConvertModel
    let text: DistanceText
    let onEdit: () -> Void

    var body: some View {
        Button(action: onEdit) {
            VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                if model.isBlank {
                    CardHeader(title: "convert.sets.title", action: "action.add", icon: "plus")
                    Text("convert.sets.blank").oddFont(.heading)
                    Text("convert.sets.example").oddFont(.callout).foregroundStyle(Palette.textSecondary)
                } else {
                    CardHeader(title: "convert.sets.title", action: "action.change", icon: "pencil")
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: Space.gutter) {
                            figure(.panelHero).fixedSize()
                            Spacer(minLength: 0)
                            details.lineLimit(1).fixedSize()
                        }
                        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
                            figure
                            details
                        }
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .padding(Space.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(PanelButtonStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityHint(Text("convert.sets.hint"))
        .accessibilityAddTraits(.isButton)
    }

    private var figure: some View {
        ViewThatFits(in: .horizontal) {
            figure(.panelHero)
            figure(.heading)
        }
    }

    private var details: some View {
        Text(subtitle).oddFont(.callout).foregroundStyle(Palette.textSecondary)
    }

    private func figure(_ style: OddFont) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.rhythm) {
            Text(
                verbatim:
                    "\(model.set.reps.formatted(.number.locale(text.locale))) × \(text.number(model.set.distancePerRep, in: model.set.unit))"
            )
            .oddFont(style)
            Text(DistanceText.shortUnit(model.set.unit)).oddFont(.heading)
        }
        .lineLimit(1)
    }

    private var restSeconds: Int {
        SetText.restBetween(reps: model.set.reps, seconds: model.set.restSeconds)
    }

    /// "Freestyle · 15 s rest", or the rest alone without a name.
    private var subtitle: String {
        [model.row.label, SetText.rest(seconds: restSeconds)].compactMap { $0 }.joined(separator: " · ")
    }

    private var spoken: String {
        let title = String(localized: "convert.sets.title")
        guard !model.isBlank else { return "\(title). \(String(localized: "convert.sets.blank"))" }
        let distance = text.spoken(model.set.distancePerRep, in: model.set.unit)
        let times = String(localized: "spoken.times \(model.set.reps) \(distance)")
        let details = [times, model.row.label, SetText.spokenRest(seconds: restSeconds)].compactMap { $0 }
        return "\(title). \(details.joined(separator: ", "))"
    }
}
