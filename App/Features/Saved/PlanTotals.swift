import OddPoolCore
import SwiftUI

/// "60 lengths", "1,200 m" and the finish wall.
struct PlanTotals: View {
    let plan: SavedPlan
    let text: DistanceText

    var body: some View {
        FlowLayout(spacing: Space.gutter) {
            Text("unit.length \(plan.totalLengths)").oddFont(.panelHero)
            VStack(alignment: .leading, spacing: Space.rhythm / 4) {
                Text(text.short(plan.actualDistance, in: plan.totalsUnit)).oddFont(.bodyStrong)
                Text(plan.finishWall == .start ? "wall.arrow.start" : "wall.arrow.far").oddFont(.callout)
            }
        }
    }
}

extension SavedPlan {
    var totalsUnit: LengthUnit { sourceRows.sharedUnit ?? pool.unit }
}
