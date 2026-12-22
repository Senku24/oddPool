import Foundation
import OddPoolCore

/// Changes to saved plans and custom pools.
extension AppModel {
    func rename(_ id: SavedPlan.ID, to title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = library.plans.firstIndex(where: { $0.id == id }),
            library.plans[index].title != trimmed
        else { return }
        changeLibrary { $0.plans[index] = $0.plans[index].renamed(trimmed, now: now()) }
    }

    func duplicate(_ id: SavedPlan.ID) {
        guard let plan = library.plans.first(where: { $0.id == id }) else { return }
        let title = PlanTitle.duplicate(of: plan.title, existing: library.plans.map(\.title))
        changeLibrary { $0.plans.append(plan.duplicated(title: title, now: now())) }
        toast = Toast(message: String(localized: "saved.duplicated \(title)"))
    }

    func deletePlan(_ id: SavedPlan.ID) {
        guard library.plans.contains(where: { $0.id == id }) else { return }
        changeLibrary {
            $0.plans.removeAll { $0.id == id }
            if $0.pinnedPlanId == id { $0.pinnedPlanId = nil }
        }
        forgetOldDeckPositions()
    }

    func saveCopy(_ copy: SavedPlan) {
        changeLibrary(stamping: .saved) { $0.plans.append(copy) }
    }

    /// The same source rows converted for another pool, not yet saved.
    func copy(of plan: SavedPlan, for pool: Pool, text: DistanceText) -> SavedPlan? {
        try? SavedPlan(
            title: PlanTitle.copy(of: plan.title, pool: pool, text: text), pool: pool, rows: plan.sourceRows,
            strategy: plan.strategy, returnAfterEachRep: plan.returnAfterEachRep, now: now())
    }

    // MARK: Pools

    /// Adds a custom pool, or finds the same one already there.
    @discardableResult
    func addPool(_ pool: Pool, name: String?) -> StoredPool {
        let new = StoredPool(name: name, pool: pool, createdAt: now())
        if let existing = library.pools.first(where: { $0.pool == new.pool && $0.name == new.name }) { return existing }
        changeLibrary { $0.pools.append(new) }
        return new
    }

    func deletePool(_ id: StoredPool.ID) {
        guard library.pools.contains(where: { $0.id == id }) else { return }
        changeLibrary { $0.pools.removeAll { $0.id == id } }
    }
}
