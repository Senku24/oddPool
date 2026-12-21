import Foundation

/// A row in the workout list, with its position and an identity that is renewed after each drop.
///
/// Inside a `NavigationStack`, `List` can keep drawing the old order after a drag (seen on iOS 27.2
/// with rows about 90 pt tall), although the data is right. New identities make it rebuild the rows.
struct WorkoutSlot: Identifiable, Equatable {
    struct ID: Hashable {
        let row: WorkoutRow.ID
        let dropCount: Int
    }

    let row: WorkoutRow
    let index: Int
    let id: ID

    static func slots(for rows: [WorkoutRow], dropCount: Int) -> [WorkoutSlot] {
        rows.enumerated().map { index, row in
            WorkoutSlot(row: row, index: index, id: ID(row: row.id, dropCount: dropCount))
        }
    }
}
