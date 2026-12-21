import Foundation

/// What the sheet after a pin says (design.md §8 Pin).
struct PinDone: Identifiable, Equatable {
    let id = UUID()
    let plan: SavedPlan
    /// The plan that was pinned before.
    let replacedTitle: String?
    /// The three steps are open the first time, and one tap away later.
    let showsSteps: Bool
}
