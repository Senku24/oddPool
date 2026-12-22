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

    @Test("With the setting off nothing starts, and turning it off ends a running activity")
    func settingOff() async {
        let off = await model(preferences: WorkoutActivityPreferences(isShown: false))
        off.open(plan)
        off.start()
        off.next()
        await off.finishWriting()
        #expect(!host.events.contains { $0 != .clear })
    }
}
