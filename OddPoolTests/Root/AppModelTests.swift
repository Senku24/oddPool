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

    @Test("Saving needs a picked strategy, stores the plan and plays one haptic")
    func saveQuick() async throws {
        let app = try await model()
        app.savePlan(text: text)
        #expect(app.library.plans.isEmpty && haptics.count == 0)
        app.convert.quick.choose(.matchDistance)
        app.savePlan(text: text)
        let plan = try #require(app.library.plans.first)
        #expect(plan.title == "Sample workout")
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

    @Test("Deleting a plan clears its pin and offers Save again")
    func deletePlan() async throws {
        let app = try await model()
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        let id = app.library.plans[0].id
        app.pin(id)
        await app.finishWriting()
        #expect(app.library.pinnedPlan?.id == id && app.stamp == .pinned)
        app.deletePlan(id)
        #expect(app.library.pinnedPlanId == nil && app.currentPlan == nil)
    }

    @Test("Deleting a set names the wall that moved, and Undo restores the draft")
    func deleteRowUndo() async throws {
        let app = try await model()
        app.loadDemo()
        let rows = app.convert.workout.rows
        app.deleteRow(rows[3].id)
        #expect(app.toast?.message == "Sprint deleted. Easy now ends at Far.")
        #expect(app.convert.workout.rows.count == 4)
        app.undo()
        #expect(app.convert.workout.rows == rows)
        app.deleteRow(rows[4].id)
        #expect(app.toast?.message == "Easy deleted.")
    }

    @Test("A later edit removes Undo, so it cannot discard that edit")
    func undoExpires() async throws {
        let app = try await model()
        app.loadDemo()
        app.deleteRow(app.convert.workout.rows[0].id)
        app.draftChanged()
        #expect(app.toast != nil)
        app.convert.workout.setStrategy(.keepReps)
        app.draftChanged()
        #expect(app.toast == nil)
        app.undo()
        #expect(app.convert.workout.rows.count == 4)
    }

    @Test("Replacing an edited draft offers Undo; an untouched sample does not")
    func replaceDraft() async throws {
        let app = try await model()
        app.loadDemo()
        #expect(app.toast == nil)
        let demo = app.convert.draft
        app.convert.quick.choose(.matchDistance)
        app.convert.setMode(.quick)
        app.savePlan(text: text)
        let edited = app.convert.draft
        app.editCopy(of: app.library.plans[0])
        #expect(app.toast?.message.hasSuffix("Your earlier draft was replaced.") == true)
        #expect(app.convert.workout.rows.count == 1 && app.convert.mode == .workout)
        app.undo()
        #expect(app.convert.draft == edited && app.convert.workout.rows == demo.workout.rows)
        #expect(app.toast?.message == "Your earlier draft is back.")
    }

    @Test("New workout empties the sets, keeps the pool, the strategy, Return and Quick, and can be undone")
    func newWorkout() async throws {
        let app = try await model()
        app.loadDemo()
        app.convert.update(pool: try ConvertFixtures.pool(25))
        app.convert.setReturnAfterEachRep(true)
        app.savePlan(text: text)
        let before = app.convert.draft
        app.newWorkout()
        let workout = app.convert.workout
        #expect(app.convert.mode == .workout && workout.rows.isEmpty && !workout.isSample && workout.title == nil)
        #expect(workout.pool == before.pool && workout.returnAfterEachRep && workout.strategy == .matchDistance)
        #expect(app.convert.draft.quick == before.quick && app.currentPlan == nil)
        #expect(app.library.plans.count == 1, "The saved plan stays")
        #expect(app.toast?.message == "New workout started. Your earlier draft was replaced.")
        app.undo()
        #expect(app.convert.draft == before)
    }

    @Test("New workout from Quick opens an empty workout, with nothing to undo when there were no sets")
    func newWorkoutFromQuick() async throws {
        let app = try await model()
        app.convert.updateQuick(set: try ConvertFixtures.set(reps: 6, metres: 50), label: "Free")
        app.newWorkout()
        #expect(app.convert.mode == .workout && app.convert.workout.rows.isEmpty && app.toast == nil)
        #expect(app.convert.quick.set.reps == 6)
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

    @Test("The draft is restored on a cold start; an unreadable one is reported")
    func restoreDraft() async throws {
        let draft = try ConvertDraft.sample().loadingDemo()
        #expect(try await model(store: FakeStore(draft: .draft(draft))).convert.draft == draft)
        #expect(try await model(store: FakeStore(draft: .unreadable)).toast != nil)
    }

    @Test("Copy for another pool converts the original rows and leaves the plan alone")
    func copyForPool() async throws {
        let app = try await model()
        app.loadDemo()
        app.savePlan(text: text)
        let plan = app.library.plans[0]
        let pool = try Pool(length: .whole(25, .metres), unit: .metres)
        let copy = try #require(app.copy(of: plan, for: pool, text: text))
        app.saveCopy(copy)
        #expect(copy.title == "Sample workout (25\u{00A0}m)")
        #expect(copy.sourceRows == plan.sourceRows && copy.totalLengths == 48)
        #expect(app.library.plans == [plan, copy])
    }

    @Test("Deleting a pool leaves saved plans as they are; adding the same pool twice keeps one")
    func pools() async throws {
        let app = try await model()
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        let plans = app.library.plans
        let pool = app.addPool(plans[0].pool, name: " Lido ")
        #expect(app.addPool(plans[0].pool, name: "Lido") == pool && app.library.pools.count == 1)
        app.deletePool(pool.id)
        #expect(app.library.pools.isEmpty && app.library.plans == plans)
    }

    @Test("Names: rename ignores blanks, duplicates take the next free number")
    func names() async throws {
        let app = try await model()
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        let id = app.library.plans[0].id
        app.rename(id, to: "  ")
        app.rename(id, to: " Steady ")
        app.duplicate(id)
        app.duplicate(id)
        #expect(app.library.plans.map(\.title) == ["Steady", "Steady 2", "Steady 3"])
    }

    @Test("The rep-change message lists each set and the added rest")
    func repChanges() async throws {
        let app = try await model()
        app.loadDemo()
        app.savePlan(text: text)
        let message = RepChangeText.message(for: app.library.plans[0].repChanges, locale: text.locale)
        #expect(message == "Free: 8 → 10 reps\nSprint: 4 → 5 reps\nThat adds 1 minute of rest.")
    }

    @Test("An unsaved workout opens in Deck without being saved, and keeps its place after a relaunch")
    func unsavedDeck() async throws {
        let app = try await model()
        #expect(app.workoutToSwim(text: text) == nil, "Quick needs a picked strategy first")
        app.loadDemo()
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

    @Test("Deleting a plan forgets its Deck place")
    func deleteForgetsPlace() async throws {
        let app = try await model()
        app.loadDemo()
        app.savePlan(text: text)
        let plan = app.library.plans[0]
        app.deck.open(plan)
        app.deck.start()
        app.deck.next()
        app.deck.close()
        app.deletePlan(plan.id)
        await app.deck.finishWriting()
        #expect(await store.deckPositions == DeckPositions())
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

    @Test("Opening a workout for another pool leaves no Quick set tied to a plan for the old pool")
    func quickPlanFollowsPool() async throws {
        let app = try await model()
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        let saved = app.library.plans[0]
        let pool = try ConvertFixtures.pool(25)
        app.editCopy(of: try #require(app.copy(of: saved, for: pool, text: text)))
        app.convert.setMode(.quick)
        #expect(app.currentPlan == nil)
        #expect(app.workoutToSwim(text: text)?.pool == pool)

        app.convert.update(pool: pool)
        app.savePlan(text: text)
        app.loadDemo()
        app.convert.setMode(.quick)
        #expect(app.workoutToSwim(text: text)?.pool == app.convert.pool)
    }

    /// The demo, unsaved, left on its third set (index 2).
    private func leftOnThirdSet() async throws -> AppModel {
        let app = try await model()
        app.loadDemo()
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

    @Test("Changing an unsaved workout up to the set it was left on forgets the place")
    func changedWorkoutForgetsPlace() async throws {
        let changes: [(AppModel) throws -> Void] = [
            { app in app.convert.editWorkout { $0.move(from: IndexSet(integer: 1), to: 3) } },
            { app in app.convert.editWorkout { $0.delete($0.rows[1].id) } },
            { app in app.convert.workout.setStrategy(.keepReps) },
            { app in try app.convert.update(pool: ConvertFixtures.pool(25)) },
        ]
        for change in changes {
            let app = try await leftOnThirdSet()
            try change(app)
            #expect(try resumeIndex(app) == nil)
        }
        // Moving the first set away and back must not bring the old place back either.
        let app = try await leftOnThirdSet()
        let first = app.convert.workout.rows[0].id
        app.convert.editWorkout { $0.move(first, by: 1) }
        app.draftChanged()
        app.convert.editWorkout { $0.move(first, by: -1) }
        #expect(try resumeIndex(app) == nil)
    }

    @Test("Adding a set at the end keeps the place")
    func addedSetKeepsPlace() async throws {
        let app = try await leftOnThirdSet()
        #expect(try resumeIndex(app) == 2)
        app.deck.close()
        app.convert.editWorkout { $0.duplicate($0.rows[4].id) }
        #expect(try resumeIndex(app) == 2)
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

    @Test("Saving the same workout again takes the next free name")
    func uniqueNames() async throws {
        let app = try await model()
        let set = try ConvertFixtures.set(reps: 6, metres: 50)
        app.convert.updateQuick(set: set, label: nil)
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        app.convert.quick.choose(.matchDistance)
        app.savePlan(text: text)
        #expect(app.library.plans.map(\.title) == ["6 × 50\u{00A0}m", "6 × 50\u{00A0}m 2"])
    }

    @Test("An edited copy keeps the plan's name")
    func copyKeepsName() async throws {
        let app = try await model()
        app.loadDemo()
        app.savePlan(text: text)
        app.rename(app.library.plans[0].id, to: "Long Sunday")
        app.editCopy(of: app.library.plans[0])
        app.convert.editWorkout { $0.delete($0.rows[0].id) }
        app.savePlan(text: text)
        #expect(app.library.plans.map(\.title) == ["Long Sunday", "Long Sunday 2"])
    }

    @Test("The sample changes the pool, so a swimmer who only picked a pool can undo it")
    func sampleKeepsPickedPool() async throws {
        let app = try await model()
        let picked = try ConvertFixtures.pool(25)
        app.convert.update(pool: picked)
        app.loadDemo()
        #expect(app.toast?.undo != nil)
        app.undo()
        #expect(app.convert.pool == picked && app.convert.workout.rows.isEmpty)
    }

    @Test("Return after each rep alone is also the swimmer's own change")
    func sampleKeepsReturn() async throws {
        let app = try await model()
        app.convert.setReturnAfterEachRep(false)
        #expect(!app.convert.isEdited, "Nothing changed")
        app.convert.setReturnAfterEachRep(true)
        app.loadDemo()
        app.undo()
        #expect(app.convert.returnAfterEachRep)
    }
}
