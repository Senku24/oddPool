import Foundation

/// Where each workout was left in Deck, in `deck-position.json` (docs/data/schema.md).
struct DeckPositions: Hashable, Codable, Sendable, VersionedFile {
    static let currentSchemaVersion = 1

    struct Position: Hashable, Codable, Sendable {
        /// A saved plan's id, or the first row's id for an unsaved workout.
        let planId: UUID
        /// 0-based. Never 0: the first set needs no resuming.
        let setIndex: Int
    }

    private(set) var schemaVersion = DeckPositions.currentSchemaVersion
    private(set) var positions: [Position] = []

    /// The set to resume, if there is one inside a workout of `count` sets.
    func index(for planId: UUID, count: Int) -> Int? {
        guard let index = positions.first(where: { $0.planId == planId })?.setIndex, (1..<max(count, 1)).contains(index)
        else { return nil }
        return index
    }

    mutating func set(_ index: Int, for planId: UUID) {
        remove(planId)
        if index > 0 { positions.append(Position(planId: planId, setIndex: index)) }
    }

    mutating func remove(_ planId: UUID) { positions.removeAll { $0.planId == planId } }

    /// Forgets workouts that no longer exist.
    mutating func keep(_ planIds: Set<UUID>) { positions.removeAll { !planIds.contains($0.planId) } }
}
