import OddPoolCore
import SwiftUI

/// The distance a saved plan really swims. When that is not what was planned, both are shown and
/// named, because the plan's title may carry the planned one.
struct PlanDistance: View {
    let plan: SavedPlan
    let text: DistanceText
    var alignment = HorizontalAlignment.leading

    var body: some View {
        let actual = text.short(plan.actualDistance, in: plan.pool.unit)
        if plan.delta == .zero {
            Text(actual)
        } else {
            VStack(alignment: alignment, spacing: 0) {
                Text("saved.actual \(actual)")
                Text("card.planned \(text.short(plan.plannedDistance, in: plan.plannedUnit))")
            }
        }
    }
}
