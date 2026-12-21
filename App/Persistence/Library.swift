import Foundation

/// Everything in `library.json`: custom pools, saved plans and the pinned plan (docs/data/schema.md).
struct Library: Hashable, Codable, Sendable, VersionedFile {
    static let currentSchemaVersion = 1

    private(set) var schemaVersion = Library.currentSchemaVersion
    var pools: [StoredPool] = []
    var plans: [SavedPlan] = []
    var pinnedPlanId: UUID?

    var pinnedPlan: SavedPlan? { plans.first { $0.id == pinnedPlanId } }

    /// Unpinned plans, newest change first.
    var recentPlans: [SavedPlan] {
        plans.filter { $0.id != pinnedPlanId }.sorted { $0.updatedAt > $1.updatedAt }
    }

    /// Adds what `other` has and this library does not. Items in this library win.
    func merging(_ other: Library) -> Library {
        var merged = self
        merged.pools += other.pools.filter { pool in !pools.contains { $0.id == pool.id } }
        merged.plans += other.plans.filter { plan in !plans.contains { $0.id == plan.id } }
        merged.pinnedPlanId = pinnedPlanId ?? other.pinnedPlanId
        return merged
    }
}
