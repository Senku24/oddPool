import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// When each hint shows and what retires it (design/onboarding/onboarding-plan.md §4).
@MainActor
@Suite("App hints")
struct AppHintTests {
    private let text = ConvertFixtures.english

    /// A set that ends at Far in the sample's 20 m pool: 1 × 60 m is three lengths.
    private func finishAtFar(_ app: AppModel) throws {
        app.convert.updateQuick(set: try ConvertFixtures.set(reps: 1, metres: 60), label: nil)
        app.draftChanged()
    }

    @Test("The sample hint needs a picked strategy and stays while comparing the two")
    func sampleHint() async throws {
        let app = try await AppFixtures.model()
        #expect(app.convertHint == nil)
        app.convert.quick.choose(.keepReps)
        app.draftChanged()
        #expect(app.convertHint == .makeItYours)
        app.convert.quick.choose(.matchDistance)
        app.draftChanged()
        #expect(app.convertHint == .makeItYours)
        app.hints.markSeen(.makeItYours)
        #expect(app.convertHint == nil)
    }

    @Test("Using your own set or pool, saving, or opening Deck retires the sample hint")
    func sampleHintRetires() async throws {
        let actions: [(AppModel) throws -> Void] = [
            { try $0.convert.updateQuick(set: ConvertFixtures.set(reps: 6, metres: 40), label: nil) },
            { try $0.convert.update(pool: ConvertFixtures.pool(25)) },
            { $0.savePlan(text: text) },
            { $0.openShownWorkout(text: text) },
        ]
        for action in actions {
            let app = try await AppFixtures.model()
            app.convert.quick.choose(.keepReps)
            app.draftChanged()
            #expect(app.convertHint == .makeItYours)
            try action(app)
            app.draftChanged()
            #expect(!app.hints.isAvailable(.makeItYours))
        }
    }

    @Test("The walls hint shows at the first Far finish and goes with the next change")
    func wallsHint() async throws {
        let app = try await AppFixtures.model()
        try finishAtFar(app)
        #expect(app.convertHint == .wallsExplained)
        app.wallsHintAppeared()
        app.draftChanged()
        #expect(app.convertHint == .wallsExplained, "Nothing changed yet")
        app.convert.updateQuick(set: try ConvertFixtures.set(reps: 1, metres: 20), label: nil)
        app.draftChanged()
        #expect(app.convertHint == nil && !app.hints.isAvailable(.wallsExplained))
    }

    @Test("A workout that ends at Far shows the walls hint; a warning takes its place")
    func wallsHintWorkoutAndWarning() async throws {
        let app = try await AppFixtures.model()
        app.convert.setMode(.workout)
        let row = WorkoutRow(label: nil, set: try ConvertFixtures.set(reps: 1, metres: 60))
        app.convert.editWorkout { $0.append(row) }
        let finish = try #require(app.convert.workout.summary?.finishWall)
        #expect((app.convertHint == .wallsExplained) == (finish == .far))

        let warned = try await AppFixtures.model()
        // 1 × 5 m in a 50 m pool: Match distance is impossible, and that notice takes the hint's place.
        warned.convert.update(pool: try ConvertFixtures.pool(50))
        warned.convert.updateQuick(set: try ConvertFixtures.set(reps: 1, metres: 5), label: nil)
        warned.convert.quick.choose(.keepReps)
        #expect(warned.convert.quick.selected?.finishWall(startingAt: .start) == .far)
        #expect(warned.convert.quick.result?.matchUnavailable == true)
        #expect(warned.convertHint == nil)
    }

    @Test("The Saved hint needs a workout and goes after leaving the tab")
    func savedHint() async throws {
        let app = try await AppFixtures.model()
        app.selectedTab = .saved
        #expect(!app.showsSavedHint)
        app.selectedTab = .convert
        #expect(app.hints.isAvailable(.savedMenu), "It has not been shown yet")
        app.convert.quick.choose(.keepReps)
        app.savePlan(text: text)
        app.selectedTab = .saved
        #expect(app.showsSavedHint)
        app.selectedTab = .pace
        #expect(!app.showsSavedHint && !app.hints.isAvailable(.savedMenu))
    }

    @Test("The first pin shows the widget steps; later pins do not and name the replaced plan")
    func pinSteps() async throws {
        let app = try await AppFixtures.model()
        app.loadDemo()
        app.savePlan(text: text)
        app.duplicate(app.library.plans[0].id)
        app.pin(app.library.plans[0].id)
        #expect(app.pinDone == nil, "Not before it is stored")
        await app.finishWriting()
        #expect(app.pinDone?.showsSteps == true && app.pinDone?.replacedTitle == nil)
        app.closePinDone()
        #expect(app.pinDone == nil)
        app.pin(app.library.plans[1].id)
        await app.finishWriting()
        #expect(app.pinDone?.showsSteps == false && app.pinDone?.replacedTitle == "Sample workout")
    }

    @Test("A phone with saved plans and no hint record shows no hints")
    func existingData() async throws {
        let app = try await AppFixtures.model(store: FakeStore(library: Library(plans: [try DeckFixtures.plan()])))
        #expect(!app.showsSavedHint && !app.hints.isAvailable(.makeItYours))
    }
}
