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
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Space.rhythm / 2) {
            Text(plan.title).oddFont(.bodyStrong)
            Text(
                "\(String(localized: "pool.chip \(text.short(plan.pool.length, in: plan.pool.unit))")) · \(SavedDate.text(for: plan.updatedAt, locale: text.locale))"
            )
            .oddFont(.caption)
            .foregroundStyle(Palette.textSecondary)
        }
    }

    private func totals(alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Space.rhythm / 2) {
            Text("unit.length \(plan.totalLengths)").oddFont(.bodyStrong)
            HStack(spacing: Space.gutter) {
                Text(text.short(plan.actualDistance, in: plan.totalsUnit))
                Text(plan.finishWall == .start ? "wall.arrow.start" : "wall.arrow.far")
            }
            .oddFont(.caption)
        }
    }
}
