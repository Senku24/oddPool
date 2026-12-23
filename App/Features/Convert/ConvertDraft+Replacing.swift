import OddPoolCore

/// The drafts Convert starts from or is given: a blank one, a new workout, a copy of a saved plan.
extension ConvertDraft {
    /// The first launch: no set yet, in a 25-unit pool.
    /// - Throws: only if these literals fall outside `InputLimits` (a programming error the tests catch).
    static func blank(unit: LengthUnit = .metres) throws(ValidationError) -> ConvertDraft {
        // Quick always holds a row. This one is never shown, converted, saved or swum while `isBlank`.
        let placeholder = try SourceSet(reps: 1, distancePerRep: .whole(100, unit), unit: unit, restSeconds: 0)
        return ConvertDraft(
            mode: .quick, pool: try Pool(length: .whole(25, unit), unit: unit), returnAfterEachRep: false,
            quick: Quick(row: WorkoutRow(label: nil, set: placeholder), choice: nil, isBlank: true),
            workout: Workout(rows: [], strategy: .keepReps), isEdited: false)
    }

    /// Drops the samples an earlier version showed, when they were never changed.
    func withoutSample() -> ConvertDraft {
        var draft = self
        if quick.isBlank { (draft.quick.choice, draft.quick.savedPlanId) = (nil, nil) }
        if workout.isSample { draft.workout = Workout(rows: [], strategy: workout.strategy) }
        return draft
    }

    /// This draft with an empty workout in the same pool, with the same strategy and return setting.
    func startingNewWorkout() -> ConvertDraft {
        replacingWorkout(
            with: Workout(rows: [], strategy: workout.strategy), pool: pool, returnAfterEachRep: returnAfterEachRep)
    }

    /// This draft with a saved plan's rows and settings as a new, unsaved workout.
    func loadingCopy(of plan: SavedPlan) -> ConvertDraft {
        replacingWorkout(
            with: Workout(rows: plan.sourceRows, strategy: plan.strategy, title: plan.title),
            pool: plan.pool, returnAfterEachRep: plan.returnAfterEachRep)
    }

    /// Both modes share the pool and the return setting, so the Quick set may convert differently now:
    /// it then no longer matches the plan it was saved as.
    private func replacingWorkout(with workout: Workout, pool: Pool, returnAfterEachRep: Bool) -> ConvertDraft {
        var draft = self
        if draft.pool != pool || draft.returnAfterEachRep != returnAfterEachRep { draft.quick.savedPlanId = nil }
        draft.mode = .workout
        draft.pool = pool
        draft.returnAfterEachRep = returnAfterEachRep
        draft.workout = workout
        return draft
    }
}
