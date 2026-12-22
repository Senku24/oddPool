import OddPoolCore
import SwiftUI

/// The pinned plan on Water with its PINNED sticker and total lengths.
struct PinnedPlanCard: View {
    let plan: SavedPlan
    let text: DistanceText

    var body: some View {
        VStack(alignment: .leading, spacing: Space.rhythm) {
            FlowLayout(spacing: Space.gutter) {
                Text(plan.title).oddFont(.heading)
                Sticker(text: String(localized: "pin.stamp"))
            }
            // For the … button.
            .padding(.trailing, Space.hit - Space.gutter)
            Badge(
                text: String(localized: "pool.chip \(text.short(plan.pool.length, in: plan.pool.unit))"),
                fill: Palette.action)
            PlanTotals(plan: plan, text: text)
        }
        .padding(Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            PlanSpeech.label(
                [plan.title, String(localized: "action.pinned")] + PlanSpeech.totals(of: plan, text: text)))
    }
}
