import Foundation
import Observation

/// Moves through a workout one set at a time, remembers the place, and keeps the Live Activity in
/// step. The Deck screen and the Lock Screen button both act through it.
@MainActor
@Observable
final class DeckModel {
    private(set) var session: DeckSession?
    /// Set while Deck asks "Pick up where you left off?" (0-based).
    private(set) var resumeIndex: Int?
    /// The workout finished last, as it was swum. An unsaved one may have changed on Convert since.
    private(set) var finishedPlan: SavedPlan?
    /// The DONE stamp.
    private(set) var isStampShown = false
    private(set) var writeFailed = false

    private var positions = DeckPositions()
    private let store: any PlanStoring
    private let haptics: any Haptics
    private let activityHost: any WorkoutActivityHosting
    private let preferences: () -> WorkoutActivityPreferences
    private let text: DistanceText
    private let onFinish: () -> Void
    private var lastWrite: Task<Void, Never>?
    private var lastActivityChange: Task<Void, Never>?

    init(
        store: any PlanStoring, haptics: any Haptics, activityHost: any WorkoutActivityHosting,
        preferences: @escaping () -> WorkoutActivityPreferences, text: DistanceText = DistanceText(),
        onFinish: @escaping () -> Void = {}
    ) {
        self.store = store
        self.haptics = haptics
        self.activityHost = activityHost
        self.preferences = preferences
        self.text = text
        self.onFinish = onFinish
    }

    func load() async { positions = await store.loadDeckPositions() }

    // MARK: Opening and closing

    /// Shows a workout's first set without starting it, asking first when it was left part-way. Nothing reaches the Lock
    /// Screen before `start()`.
    func open(_ plan: SavedPlan) {
        session = DeckSession(plan: plan)
        resumeIndex = positions.index(for: plan.id, count: plan.confirmedResults.count)
        isStampShown = false
    }

    /// "Start workout" outside Deck: opens the workout and starts it. One left part-way asks first.
    func begin(_ plan: SavedPlan) {
        open(plan)
        start()
    }

    /// "Start workout": from here the sets move, the screen stays on and the Live Activity shows.
    func start() {
        guard resumeIndex == nil, let session, !session.isStarted, !session.isOverview else { return }
        self.session?.start()
        updateActivity()
    }

    /// Carries on from the set it was left on.
    func resume() {
        guard let resumeIndex, let plan = session?.plan else { return }
        self.resumeIndex = nil
        session = DeckSession(plan: plan, index: resumeIndex)
        start()
    }

    /// Forgets the old place and starts from the first set.
    func startOver() {
        resumeIndex = nil
        storePosition()
        start()
    }

    /// Opens a finished workout's summary, from its Lock Screen card.
    func openSummary(_ plan: SavedPlan) {
        var finished = DeckSession(plan: plan, index: plan.confirmedResults.count - 1)
        finished.finish()
        resumeIndex = nil
        session = finished
    }

    /// Shows a plan's summary before it is swum, from a widget.
    func openOverview(_ plan: SavedPlan) {
        resumeIndex = nil
        session = DeckSession(plan: plan, isOverview: true)
    }

    /// Closes Deck. The set is remembered; a finished workout keeps its Lock Screen summary.
    func close() {
        guard let session else { return }
        self.session = nil
        resumeIndex = nil
        isStampShown = false
        if session.isSwimming { changeActivity { await $0.clear() } }
    }

    // MARK: Moving

    func next() {
        guard resumeIndex == nil, session?.isSwimming == true else { return }
        session?.advance()
        moved()
        if session?.isDone == true {
            finishedPlan = session?.plan
            isStampShown = true
            haptics.success()
            onFinish()
        }
    }

    /// The previous set, or "Back to last set" from the summary.
    func previous() {
        guard resumeIndex == nil, let session, session.isDone || (session.isSwimming && session.index > 0) else {
            return
        }
        self.session?.goBack()
        isStampShown = false
        moved()
    }

    /// The Lock Screen button: acts only while `setNumber` (1-based) is still the current set.
    func finishSet(_ setNumber: Int, of workoutId: UUID) {
        guard session?.plan.id == workoutId, session?.current?.position == setNumber else { return }
        next()
    }

    func clearStamp() { isStampShown = false }

    private func moved() {
        storePosition()
        updateActivity()
    }

    /// The screen stays on while a started workout shows a set, so it can be read from the water.
    var keepsScreenOn: Bool { session?.isSwimming == true }

    // MARK: Remembering the set

    /// Forgets the place in one workout when `isStale` says so of the set it was left on (0-based).
    func forgetPosition(for planId: UUID, where isStale: (Int) -> Bool) {
        guard let index = positions.index(for: planId, count: .max), isStale(index) else { return }
        positions.remove(planId)
        persist()
    }

    /// Forgets workouts that no longer exist.
    func keepPositions(for planIds: Set<UUID>) {
        var kept = positions
        kept.keep(planIds)
        guard kept != positions else { return }
        positions = kept
        persist()
    }

    func retryWrite() async {
        guard writeFailed else { return }
        persist()
        await finishWriting()
    }

    /// Waits for writes and Live Activity changes already started.
    func finishWriting() async {
        await lastWrite?.value
        await lastActivityChange?.value
    }

    /// Erase all data: forgets every place and clears the Lock Screen. The store deletes the file.
    func erase() async {
        (session, resumeIndex, finishedPlan, isStampShown, writeFailed) = (nil, nil, nil, false, false)
        positions = DeckPositions()
        changeActivity { await $0.clear() }
        await finishWriting()
    }

    private func storePosition() {
        guard let session else { return }
        var updated = positions
        updated.set(session.isDone ? 0 : session.index, for: session.plan.id)
        guard updated != positions else { return }
        positions = updated
        persist()
    }

    /// Writes run one after another and always write the latest positions.
    private func persist() {
        lastWrite = Task { [previous = lastWrite] in
            await previous?.value
            do {
                try await store.saveDeckPositions(positions)
                writeFailed = false
            } catch {
                writeFailed = true
            }
        }
    }

    // MARK: Live Activity

    /// Makes the Live Activity match Deck and the two settings. Settings calls this after a change.
    func updateActivity() {
        let preferences = preferences()
        // Also takes away a finished workout's summary, which outlives its session.
        guard preferences.isShown else { return changeActivity { await $0.clear() } }
        guard let session, session.isStarted else { return }
        let state = WorkoutActivityContent.state(for: session, hidesSetNames: preferences.hidesSetNames, text: text)
        if session.isDone { return changeActivity { await $0.finish(state) } }
        let attributes = WorkoutActivityContent.attributes(for: session.plan, text: text)
        changeActivity { await $0.show(attributes, state) }
    }

    /// After a relaunch: carries on a workout still on the Lock Screen, and clears one that was
    /// abandoned or whose workout is gone. A done summary is left to clear by itself.
    func restoreRunning(plan: (UUID) -> SavedPlan?) async {
        guard session == nil, let running = activityHost.running, let setNumber = running.setNumber else { return }
        if !running.isStale, preferences().isShown, let plan = plan(running.workoutId) {
            session = DeckSession(plan: plan, index: setNumber - 1, isStarted: true)
            storePosition()
        } else {
            await activityHost.clear()
        }
    }

    /// Changes run in order, so a slow update cannot land after a later one.
    private func changeActivity(_ change: @escaping @MainActor (any WorkoutActivityHosting) async -> Void) {
        lastActivityChange = Task { [previous = lastActivityChange, activityHost] in
            await previous?.value
            await change(activityHost)
        }
    }
}
