import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// Moving through a workout, remembering the set, and driving the Live Activity (app.md §04, ADR 0004).
@MainActor
@Suite("Deck model")
struct DeckModelTests {
    private final class CountingHaptics: Haptics {
        var count = 0
        func success() { count += 1 }
    }

    private let store = FakeStore()
    private let haptics = CountingHaptics()
    private let host = FakeActivityHost()
    private let plan: SavedPlan

    init() throws { plan = try DeckFixtures.plan() }

    private func model(
        store: FakeStore? = nil, preferences: WorkoutActivityPreferences = WorkoutActivityPreferences()
    ) async -> DeckModel {
        let deck = DeckModel(
            store: store ?? self.store, haptics: haptics, activityHost: host, preferences: { preferences })
        await deck.load()
        return deck
    }

    @Test("Next walks every set, then Done shows the summary with one haptic and forgets the place")
    func walkThrough() async {
        let deck = await model()
        deck.open(plan)
        deck.start()
        for index in 1...4 {
            deck.next()
            #expect(deck.session?.index == index)
        }
        #expect(haptics.count == 0)
        await deck.finishWriting()
        #expect(await store.deckPositions.index(for: plan.id, count: 5) == 4)
        deck.next()
        #expect(deck.session?.isDone == true && deck.isStampShown && haptics.count == 1)
        deck.next()
        #expect(haptics.count == 1, "Done cannot run twice")
        await deck.finishWriting()
        #expect(await store.deckPositions == DeckPositions())
        #expect(host.events == [.show(set: 1), .show(set: 2), .show(set: 3), .show(set: 4), .show(set: 5), .finish])
    }

    @Test("Opening shows the first set and touches nothing on the Lock Screen until Start workout")
    func opensAsAPreview() async {
        let deck = await model()
        deck.open(plan)
        #expect(deck.session?.current?.position == 1 && deck.session?.isStarted == false)
        #expect(deck.session?.isSwimming == false, "So closing asks nothing")
        deck.next()
        deck.finishSet(1, of: plan.id)
        deck.updateActivity()
        #expect(deck.session?.index == 0, "Sets move only once started")
        deck.close()
        await deck.finishWriting()
        #expect(deck.session == nil && host.events.isEmpty)
        #expect(await store.deckPositions == DeckPositions())

        deck.open(plan)
        deck.start()
        deck.start()
        await deck.finishWriting()
        #expect(deck.session?.isSwimming == true && host.events == [.show(set: 1)])
    }

    @Test("Back to last set reopens set 5 and restarts the Live Activity")
    func undoDone() async {
        let deck = await model()
        deck.open(plan)
        deck.start()
        for _ in 1...5 { deck.next() }
        deck.previous()
        #expect(deck.session?.isDone == false && deck.session?.index == 4)
        await deck.finishWriting()
        #expect(host.events.suffix(2) == [.finish, .show(set: 5)])
        #expect(await store.deckPositions.index(for: plan.id, count: 5) == 4)
    }

    @Test("Ending keeps the set; reopening offers it, also after a cold start")
    func resume() async {
        let deck = await model()
        deck.open(plan)
        deck.start()
        deck.next()
        deck.next()
        deck.close()
        #expect(deck.session == nil)
        await deck.finishWriting()
        #expect(host.events.last == .clear)

        let relaunched = await model()
        relaunched.open(plan)
        #expect(relaunched.session?.index == 0 && relaunched.resumeIndex == 2)
        relaunched.resume()
        #expect(relaunched.session?.index == 2 && relaunched.resumeIndex == nil)
        #expect(relaunched.session?.isStarted == false)
        let events = host.events
        relaunched.start()
        await relaunched.finishWriting()
        #expect(host.events == events + [.show(set: 3)])
    }

    @Test("Start over forgets the old place")
    func startOver() async {
        var positions = DeckPositions()
        positions.set(3, for: plan.id)
        let store = FakeStore(deckPositions: positions)
        let deck = await model(store: store)
        deck.open(plan)
        await deck.finishWriting()
        deck.start()
        #expect(deck.session?.isStarted == false, "The question comes first")
        deck.startOver()
        #expect(deck.session?.index == 0 && deck.resumeIndex == nil)
        await deck.finishWriting()
        #expect(await store.deckPositions == DeckPositions())
        #expect(host.events.isEmpty)
    }

    @Test("A place outside the workout is not offered")
    func invalidPosition() async {
        var positions = DeckPositions()
        positions.set(9, for: plan.id)
        let deck = await model(store: FakeStore(deckPositions: positions))
        deck.open(plan)
        #expect(deck.resumeIndex == nil && deck.session?.index == 0)
    }

    @Test("The Lock Screen button acts only on the set it was drawn for")
    func staleTap() async {
        let deck = await model()
        deck.open(plan)
        deck.start()
        deck.finishSet(1, of: plan.id)
        deck.finishSet(1, of: plan.id)
        #expect(deck.session?.index == 1)
        deck.finishSet(2, of: UUID())
        #expect(deck.session?.index == 1)
    }

    @Test("Closing the summary leaves the done activity up")
    func closeSummary() async {
        let deck = await model()
        deck.open(plan)
        deck.start()
        for _ in 1...5 { deck.next() }
        deck.close()
        await deck.finishWriting()
        #expect(deck.session == nil && host.events.last == .finish)
    }

    @Test("With the setting off nothing starts, and turning it off ends a running activity")
    func settingOff() async {
        let off = await model(preferences: WorkoutActivityPreferences(isShown: false))
        off.open(plan)
        off.start()
        off.next()
        await off.finishWriting()
        #expect(!host.events.contains { $0 != .clear })
    }

    @Test("A failed write keeps the place in memory; Try again stores it")
    func writeFailure() async {
        let deck = await model()
        await store.setFailsWrites(true)
        deck.open(plan)
        deck.start()
        deck.next()
        await deck.finishWriting()
        #expect(deck.writeFailed)
        await store.setFailsWrites(false)
        await deck.retryWrite()
        #expect(!deck.writeFailed)
        #expect(await store.deckPositions.index(for: plan.id, count: 5) == 1)
    }

    @Test("After a relaunch, a workout still on the Lock Screen carries on; an abandoned one is cleared")
    func adoptRunning() async {
        host.running = RunningWorkoutActivity(workoutId: plan.id, setNumber: 3, isStale: false)
        let deck = await model()
        await deck.restoreRunning { [plan] id in id == plan.id ? plan : nil }
        #expect(deck.session?.isStarted == true)
        #expect(deck.session?.index == 2 && !host.events.contains(.clear))

        host.running = RunningWorkoutActivity(workoutId: plan.id, setNumber: 3, isStale: true)
        let later = await model()
        await later.restoreRunning { [plan] _ in plan }
        #expect(later.session == nil && host.events.last == .clear)
    }

    @Test("After a relaunch, an activity for a deleted workout is cleared and a done summary stays")
    func orphans() async {
        host.running = RunningWorkoutActivity(workoutId: plan.id, setNumber: 3, isStale: false)
        let deck = await model()
        await deck.restoreRunning { _ in nil }
        #expect(deck.session == nil && host.events == [.clear])
        host.running = nil
        await deck.restoreRunning { _ in nil }
        #expect(host.events == [.clear])
    }

    @Test(
        "The screen stays on while a set is showing, and not before Start, on the summary, an overview or after closing"
    )
    func screenStaysOn() async {
        let deck = await model()
        #expect(!deck.keepsScreenOn)
        deck.open(plan)
        #expect(!deck.keepsScreenOn)
        deck.start()
        #expect(deck.keepsScreenOn)
        for _ in 1...5 { deck.next() }
        #expect(!deck.keepsScreenOn)
        deck.previous()
        #expect(deck.keepsScreenOn)
        deck.close()
        #expect(!deck.keepsScreenOn)
        deck.openOverview(plan)
        #expect(!deck.keepsScreenOn)
    }
}
