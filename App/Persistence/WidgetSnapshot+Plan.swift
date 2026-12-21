import Foundation
import OddPoolCore

extension WidgetSnapshot {
    /// A saved plan's confirmed totals, in its pool's unit. Never its title.
    init(plan: SavedPlan, text: DistanceText, now: Date) {
        self.init(
            planId: plan.id, totalLengths: plan.totalLengths, totalDistance: plan.actualDistance,
            finishWall: plan.finishWall, pool: plan.pool, formatter: text.formatter,
            unitLabel: DistanceText.shortUnit, generatedAt: now)
    }
}
