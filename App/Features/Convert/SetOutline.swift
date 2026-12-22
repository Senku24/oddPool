import Foundation

/// One set of a workout as it will be swum: which row, and what it converts to.
struct SetOutline: Equatable {
    let rowId: UUID
    let reps: Int
    let lengthsPerRep: Int
}
