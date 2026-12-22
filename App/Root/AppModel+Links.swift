import Foundation

/// Links from the widgets and the Live Activity (app.md §07).
extension AppModel {
    /// Opens a link once the files were read. One that is broken, or names a workout that is not
    /// here, opens Saved and says so.
    func open(_ url: URL) async {
        await load()
        guard let link = WorkoutLink(url) else { return showMissingLink() }
        switch link {
        case .deck(let id): show(plan(withId: id), deck.open)
        case .summary(let id): show(plan(withId: id), deck.openOverview)
        case .done(let id):
            if let swum = swumPlan(withId: id) {
                show(swum, deck.openSummary)
            } else {
                // Only the workout on Convert now is known, so it is shown without calling it done.
                show(plan(withId: id), deck.openOverview)
            }
        case .saved: selectedTab = .saved
        }
    }

    /// Opens the plan with `open`, unless it is being swum already. A different workout in Deck is
    /// closed first and keeps its place.
    private func show(_ plan: SavedPlan?, _ open: (SavedPlan) -> Void) {
        guard let plan else { return showMissingLink() }
        closePinDone()
        if deck.session?.id != plan.id { deck.close() }
        if deck.session?.isSwimming != true { open(plan) }
    }

    /// A finished workout with the results it was swum with: a saved plan's never change.
    private func swumPlan(withId id: UUID) -> SavedPlan? {
        library.plans.first { $0.id == id } ?? (deck.finishedPlan?.id == id ? deck.finishedPlan : nil)
    }

    private func showMissingLink() {
        selectedTab = .saved
        isLinkMissing = true
    }
}
