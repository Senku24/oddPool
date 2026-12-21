import Foundation
import Testing

@testable import OddPool

@Suite("Workout list identity")
struct WorkoutSlotTests {
    private let rows: [WorkoutRow]

    init() throws {
        rows = try SampleWorkout.demoRows()
    }

    @Test("Slots keep the order of the rows")
    func order() {
        let slots = WorkoutSlot.slots(for: rows, dropCount: 0)
        #expect(slots.map(\.row) == rows)
        #expect(slots.map(\.index) == Array(rows.indices))
    }

    @Test("Editing keeps identities, so the list animates normally")
    func stable() {
        #expect(
            WorkoutSlot.slots(for: rows, dropCount: 1).map(\.id) == WorkoutSlot.slots(for: rows, dropCount: 1).map(\.id)
        )
    }

    @Test("A drop renews every identity, so the list cannot keep its old order")
    func renewedAfterDrop() {
        let before = Set(WorkoutSlot.slots(for: rows, dropCount: 0).map(\.id))
        let after = Set(WorkoutSlot.slots(for: rows, dropCount: 1).map(\.id))
        #expect(before.count == rows.count)
        #expect(before.isDisjoint(with: after))
    }
}
