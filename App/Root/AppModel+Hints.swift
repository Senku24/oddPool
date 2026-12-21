import OddPoolCore

/// When each hint is due and what retires it (onboarding-plan.md §4). Hints never change a plan.
extension AppModel {
    /// The one hint Convert may show now. A warning goes first, and the walls come before the sample.
    var convertHint: Hint? {
        guard !hasConvertWarning else { return nil }
        if convertFinishWall == .far, hints.isAvailable(.wallsExplained) { return .wallsExplained }
        if convert.mode == .quick, isUntouchedSample, convert.quick.choice != nil, hints.isAvailable(.makeItYours) {
            return .makeItYours
        }
        return nil
    }

    var showsSavedHint: Bool { !library.plans.isEmpty && hints.isAvailable(.savedMenu) }

    /// The walls hint goes with the next change after this one.
    func wallsHintAppeared() { wallsHintDraft = convert.draft }

    /// Call after any change on Convert.
    func retireConvertHints() {
        if !isUntouchedSample { hints.markSeen(.makeItYours) }
        if let wallsHintDraft, wallsHintDraft != convert.draft {
            self.wallsHintDraft = nil
            hints.markSeen(.wallsExplained)
        }
    }

    /// Arms the hints, unless this phone already holds the swimmer's own work.
    func startHints() {
        let hasLibrary = !library.plans.isEmpty || !library.pools.isEmpty || unopenedLibraryFile != nil
        hints.start(hasExistingData: hasLibrary || convert.isEdited || !convert.quick.isSample)
    }

    /// The sample's set in the sample's pool, not saved.
    private var isUntouchedSample: Bool {
        convert.quick.isSample && convert.quick.savedPlanId == nil && convert.pool == (try? SampleWorkout.pool())
    }

    private var convertFinishWall: Wall? {
        switch convert.mode {
        case .quick: convert.quick.selected?.finishWall(startingAt: .start)
        case .workout: convert.workout.summary?.finishWall
        }
    }

    private var hasConvertWarning: Bool {
        if writeFailed { return true }
        switch convert.mode {
        case .quick:
            return convert.quick.conversionError != nil || convert.quick.result?.matchUnavailable == true
        case .workout:
            return convert.workout.conversionError != nil
        }
    }
}
