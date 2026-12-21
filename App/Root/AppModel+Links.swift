import Foundation

/// Links from the widgets and the Live Activity (app.md §07).
extension AppModel {
    /// Opens a link once the files were read. One that is broken, or names a workout that is not
    /// here, opens Saved and says so.
    func open(_ url: URL) async {
        await load()
        guard let link = WorkoutLink(url) else { return showMissingLink() }
        switch link {
        case .deck(let id): openPlan(id) { if deck.session?.isSwimming != true { deck.open($0) } }
        case .summary(let id): openPlan(id) { if deck.session?.isSwimming != true { deck.openOverview($0) } }
        case .done(let id): openPlan(id) { if deck.session?.isSwimming != true { deck.openSummary($0) } }
        case .saved: selectedTab = .saved
        }
    }

    /// `show` is called with the plan; a different workout in Deck is closed first and keeps its place.
    private func openPlan(_ id: UUID, show: (SavedPlan) -> Void) {
        guard let plan = plan(withId: id) else { return showMissingLink() }
        closePinDone()
        if deck.session?.id != id { deck.close() }
        show(plan)
    }

    private func showMissingLink() {
        selectedTab = .saved
        isLinkMissing = true
    }
}
