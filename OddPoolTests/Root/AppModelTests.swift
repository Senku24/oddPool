import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// Saving, undo, pinning and write failures (plan.md §8.3, design.md §8).
@MainActor
@Suite("App model")
struct AppModelTests {
    private final class CountingHaptics: Haptics {
        var count = 0
        func success() { count += 1 }
    }

    private let store = FakeStore()
    private let haptics = CountingHaptics()
    private let host = FakeActivityHost()
    private let text = ConvertFixtures.english

    private func model(store: FakeStore? = nil) async throws -> AppModel {
        try await AppFixtures.model(store: store ?? self.store, haptics: haptics, host: host)
    }

    @Test("The first launch is empty, and an old untouched sample opens as empty too")
    func startsEmpty() async throws {
        let defaults = HintFixtures.defaults()
        var old = try ConvertDraft.sample()
        old.quick.isBlank = true
        old.workout = ConvertDraft.Workout(
            rows: try SampleWorkout.demoRows(), strategy: .matchDistance, isSample: true)
        let app = try await AppFixtures.model(store: FakeStore(draft: .draft(old)), defaults: defaults)
        #expect(app.convert.quick.isBlank && app.convert.workout.rows.isEmpty && !app.canSave)
        #expect(app.workoutToSwim(text: text) == nil && app.isShowingWalkthrough)
        app.closeWalkthrough(addingFirstSet: true)
        #expect(!app.isShowingWalkthrough && app.wantsFirstSet)
        let later = try await AppFixtures.model(defaults: defaults)
        #expect(!later.isShowingWalkthrough, "It shows once")
    }

    @Test("Saving needs a picked strategy, stores the plan and plays one haptic")
    func saveQuick() async throws {
        let app = try await model()
        app.savePlan(text: text)
        #expect(app.library.plans.isEmpty && haptics.count == 0)
        app.convert.quick.choose(.matchDistance)
        app.savePlan(text: text)
        let plan = try #require(app.library.plans.first)
        #expect(plan.title == "Freestyle · 8 × 50\u{00A0}m")
        #expect(plan.confirmedResults.map(\.reps) == [10])
        #expect(app.currentPlan == plan)
        await app.finishWriting()
        #expect(app.stamp == .saved && haptics.count == 1)
        #expect(await store.library?.plans == [plan])
    }

    @Test("Saving twice does not duplicate; saving after a change adds a new plan and keeps the old")
    func neverOverwrites() async throws {
        let app = try await model()
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        app.savePlan(text: text)
        #expect(app.library.plans.count == 1)
        let first = app.library.plans[0]
        app.convert.updateQuick(set: try ConvertFixtures.set(reps: 6, metres: 50), label: "Free")
        #expect(app.currentPlan == nil)
        app.savePlan(text: text)
        #expect(app.library.plans.count == 2 && app.library.plans[0] == first)
        #expect(app.library.plans[1].title == "Free · 6 × 50\u{00A0}m")
    }

    @Test("Deleting a set names the wall that moved, and Undo restores the draft")
    func deleteRowUndo() async throws {
        let app = try await model()
        try app.loadDemo()
        let rows = app.convert.workout.rows
        app.deleteRow(rows[3].id)
        #expect(app.toast?.message == "Sprint deleted. Easy now ends at Far.")
        #expect(app.convert.workout.rows.count == 4)
        app.undo()
        #expect(app.convert.workout.rows == rows)
        app.deleteRow(rows[4].id)
        #expect(app.toast?.message == "Easy deleted.")
    }

    @Test("A failed write keeps the plan in memory and Try again stores it")
    func writeFailure() async throws {
        let app = try await model()
        await store.setFailsWrites(true)
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        await app.finishWriting()
        await app.writeDraft()
        #expect(app.writeFailed && app.library.plans.count == 1)
        #expect(app.stamp == nil && haptics.count == 0, "Saved must not be claimed when nothing was stored")
        await store.setFailsWrites(false)
        await app.retryWrites()
        #expect(!app.writeFailed)
        #expect(await store.library?.plans.count == 1)
        #expect(await store.draft == app.convert.draft)
    }

    @Test("Copy for another pool converts the original rows and leaves the plan alone")
    func copyForPool() async throws {
        let app = try await model()
        try app.loadDemo()
        app.savePlan(text: text)
        let plan = app.library.plans[0]
        let pool = try Pool(length: .whole(25, .metres), unit: .metres)
        let copy = try #require(app.copy(of: plan, for: pool, text: text))
        app.saveCopy(copy)
        #expect(copy.title == "Sample workout (25\u{00A0}m)")
        #expect(copy.sourceRows == plan.sourceRows && copy.totalLengths == 48)
        #expect(app.library.plans == [plan, copy])
    }

    @Test("An unsaved workout opens in Deck without being saved, and keeps its place after a relaunch")
    func unsavedDeck() async throws {
        let app = try await model()
        #expect(app.workoutToSwim(text: text) == nil, "Quick needs a picked strategy first")
        try app.loadDemo()
        let workout = try #require(app.workoutToSwim(text: text))
        app.deck.open(workout)
        app.deck.start()
        app.deck.next()
        app.deck.close()
        await app.writeDraft()
        await app.deck.finishWriting()
        #expect(app.library.plans.isEmpty)

        let draft = try #require(await store.draft)
        let later = try await model(store: FakeStore(draft: .draft(draft), deckPositions: await store.deckPositions))
        later.deck.open(try #require(later.workoutToSwim(text: text)))
        #expect(later.deck.resumeIndex == 1)
    }

    @Test("The Lock Screen button works when it has to launch the app")
    func buttonLaunchesApp() async throws {
        let plan = try DeckFixtures.plan()
        let store = FakeStore(library: Library(plans: [plan]))
        host.running = RunningWorkoutActivity(workoutId: plan.id, setNumber: 2, isStale: false)
        let app = try await model(store: store)
        await app.finishSet(2, of: plan.id)
        #expect(app.deck.session?.index == 2 && host.events == [.show(set: 3)])
        #expect(await store.deckPositions.index(for: plan.id, count: 5) == 2)
    }

    /// The demo, unsaved, left on its third set (index 2).
    private func leftOnThirdSet() async throws -> AppModel {
        let app = try await model()
        try app.loadDemo()
        app.draftChanged()
        app.deck.open(try #require(app.workoutToSwim(text: text)))
        app.deck.start()
        app.deck.next()
        app.deck.next()
        app.deck.close()
        return app
    }

    private func resumeIndex(_ app: AppModel) throws -> Int? {
        app.draftChanged()
        app.deck.open(try #require(app.workoutToSwim(text: text)))
        return app.deck.resumeIndex
    }

    @Test("Pinned is claimed only once the widget has the plan, and Try again finishes the pin")
    func pinWaitsForWidget() async throws {
        let widget = FakeWidgetWriter()
        let app = try await AppFixtures.model(store: store, widget: widget, haptics: haptics, host: host)
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        await app.finishWriting()
        app.clearStamp()
        await widget.setFailsWrites(true)
        app.pin(app.library.plans[0].id)
        await app.finishWriting()
        #expect(app.writeFailed && app.pinDone == nil && app.stamp == nil && haptics.count == 1)
        await widget.setFailsWrites(false)
        await app.retryWrites()
        #expect(!app.writeFailed && app.pinDone != nil && app.stamp == .pinned && haptics.count == 2)
    }
}
