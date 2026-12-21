import Foundation

/// One workout open in Deck and the set it is on.
struct DeckSession: Equatable, Identifiable, Sendable {
    let plan: SavedPlan
    let sets: [PlanSet]
    /// 0-based.
    private(set) var index: Int
    private(set) var isDone = false
    /// Showing the plan's summary before it is swum, from a widget. There is no current set.
    let isOverview: Bool
    /// The way the last step went, for the slide direction.
    private(set) var isMovingForward = true

    var id: SavedPlan.ID { plan.id }
    /// On a set: neither finished nor only looked at.
    var isSwimming: Bool { !isDone && !isOverview }
    var current: PlanSet? { sets.indices.contains(index) && !isOverview ? sets[index] : nil }
    var previous: PlanSet? { index > 0 ? sets[index - 1] : nil }
    var next: PlanSet? { index + 1 < sets.count ? sets[index + 1] : nil }
    var isLast: Bool { index == sets.count - 1 }

    init(plan: SavedPlan, index: Int = 0, isOverview: Bool = false) {
        self.plan = plan
        self.isOverview = isOverview
        sets = plan.sets
        self.index = min(max(index, 0), max(sets.count - 1, 0))
    }

    /// Moves to the next set, or to done after the last one.
    mutating func advance() {
        isMovingForward = true
        if isLast { isDone = true } else { index += 1 }
    }

    /// Steps back: from done to the last set, else to the previous set.
    mutating func goBack() {
        isMovingForward = false
        if isDone { isDone = false } else { index = max(index - 1, 0) }
    }

    mutating func finish() { isDone = true }
}
