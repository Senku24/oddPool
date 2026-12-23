/// When the walkthrough and the hints are due and what retires them. Neither ever changes a plan.
extension AppModel {
    var showsSavedHint: Bool { !library.plans.isEmpty && hints.isAvailable(.savedMenu) }

    /// Shows the walkthrough on a first launch, unless this phone already holds the swimmer's own work or
    /// a workout is running.
    func startHints() {
        let hasLibrary = !library.plans.isEmpty || !library.pools.isEmpty || unopenedLibraryFile != nil
        hints.start(hasExistingData: hasLibrary || convert.isEdited || !convert.quick.isBlank)
        isShowingWalkthrough = hints.isAvailable(.walkthrough) && deck.session == nil
    }

    /// Finished or skipped: it does not come back by itself.
    func closeWalkthrough(addingFirstSet: Bool) {
        hints.markSeen(.walkthrough)
        isShowingWalkthrough = false
        guard addingFirstSet else { return }
        selectedTab = .convert
        convert.setMode(.quick)
        wantsFirstSet = true
    }
}
