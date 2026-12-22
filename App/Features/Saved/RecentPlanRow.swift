import SwiftUI

/// One saved workout: title, pool, day, lengths, distance and finish wall.
struct RecentPlanRow: View {
    let plan: SavedPlan
    let text: DistanceText

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top) {
                words
                Spacer(minLength: Space.gutter)
                totals(alignment: .trailing)
            }
            VStack(alignment: .leading, spacing: Space.rhythm) {
                words
                totals(alignment: .leading)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(Space.gutter)
        // For the … button.
        .padding(.trailing, Space.hit - Space.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PlanSpeech.label([plan.title, savedDay] + PlanSpeech.totals(of: plan, text: text)))
    }

    private var savedDay: String { SavedDate.text(for: plan.updatedAt, locale: text.locale) }

    private var words: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            Text(plan.title).oddFont(.bodyStrong)
            Text(
                "\(String(localized: "pool.chip \(text.short(plan.pool.length, in: plan.pool.unit))")) · \(savedDay)"
            )
            .oddFont(.caption)
            .foregroundStyle(Palette.textSecondary)
        }
    }

    private func totals(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Space.rhythm / 2) {
            Text("unit.length \(plan.totalLengths)").oddFont(.bodyStrong)
            PlanDistance(plan: plan, text: text, alignment: alignment).oddFont(.caption)
            Text(plan.finishWall == .start ? "wall.arrow.start" : "wall.arrow.far").oddFont(.caption)
        }
    }
}
