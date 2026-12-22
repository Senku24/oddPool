import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// Reset sample and Erase all data (plan.md P8-02).
@MainActor
@Suite("Settings actions")
struct SettingsActionsTests {
    private let store = FakeStore()
    private let widget = FakeWidgetWriter()
    private let host = FakeActivityHost()
    private let defaults = HintFixtures.defaults()

    /// A model with a saved and pinned plan, a pool, changed settings and a seen hint.
    private func usedModel() async throws -> AppModel {
        let app = try await AppFixtures.model(store: store, widget: widget, host: host, defaults: defaults)
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: ConvertFixtures.english)
        let plan = try #require(app.library.plans.first)
        app.pin(plan.id)
        app.addPool(try Pool(length: .whole(33, .metres), unit: .metres), name: "Gym")
        app.preferences.defaultUnit = .yards
        app.hints.markSeen(.savedMenu)
        app.selectedTab = .saved
        await app.finishWriting()
        return app
    }

    @Test("Erasing clears files, widget, Lock Screen, settings and hints, and brings the sample back")
    func erase() async throws {
        let app = try await usedModel()
        let isErased = await app.eraseAll()
        #expect(isErased)
        #expect(app.library == Library() && app.isLoaded && !app.writeFailed)
        #expect(app.convert.draft.quick.isSample && app.convert.quick.choice == nil && app.selectedTab == .convert)
        #expect(app.preferences.defaultUnit == .metres && app.hints.isAvailable(.savedMenu))
        #expect(app.pinDone == nil && app.toast == nil && app.stamp == nil)
        #expect(await store.library == nil)
        #expect(await widget.writes.last == .some(nil))
        #expect(host.events.last == .clear)
    }

    @Test("When files cannot be erased nothing disappears and it says so")
    func eraseFails() async throws {
        let app = try await usedModel()
        await store.setFailsWrites(true)
        let isErased = await app.eraseAll()
        #expect(!isErased && app.isLoaded)
        #expect(app.library.plans.count == 1 && app.library.pools.count == 1)
        #expect(app.preferences.defaultUnit == .yards && !app.hints.isAvailable(.savedMenu))
    }

    @Test("A widget that keeps its old plan counts as not erased")
    func eraseWidgetFails() async throws {
        let app = try await usedModel()
        await widget.setFailsWrites(true)
        let isErased = await app.eraseAll()
        #expect(!isErased && app.writeFailed)
    }

    @Test("Reset sample offers Undo for the swimmer's own draft and keeps saved work")
    func resetSample() async throws {
        let app = try await usedModel()
        let own = try SourceSet(reps: 4, distancePerRep: .whole(75, .metres), unit: .metres, restSeconds: 20)
        app.convert.updateQuick(set: own, label: "Mine")
        app.resetSample()
        let sample = try SampleWorkout.set()
        #expect(app.convert.quick.isSample && app.convert.quick.set == sample)
        #expect(app.selectedTab == .convert && app.library.plans.count == 1)
        app.undo()
        #expect(app.convert.quick.set == own)
    }

    @Test("Turning the Lock Screen off clears it, even after Deck closed on a finished workout")
    func lockScreenOff() async throws {
        let app = try await usedModel()
        app.setActivityPreferences(WorkoutActivityPreferences(isShown: false))
        await app.deck.finishWriting()
        #expect(host.events.last == .clear)
        #expect(!PreferencesModel(defaults: defaults).activity.isShown)
    }
}
