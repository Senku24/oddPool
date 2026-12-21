import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// The widget follows the pinned plan (app.md §07, plan.md P7-01).
@MainActor
@Suite("Widget sync")
struct WidgetSyncTests {
    private let writer = FakeWidgetWriter()
    private let text = ConvertFixtures.english

    private func pinned(store: FakeStore = FakeStore()) async throws -> AppModel {
        let app = try await AppFixtures.model(store: store, widget: writer)
        app.loadDemo()
        app.savePlan(text: text)
        app.pin(app.library.plans[0].id)
        await app.finishWriting()
        return app
    }

    @Test("Pinning gives the widget the plan's totals; deleting the plan clears them")
    func pinAndDelete() async throws {
        let app = try await pinned()
        let snapshot = try #require(await writer.writes.last ?? nil)
        #expect(snapshot.planId == app.library.pinnedPlanId)
        #expect(snapshot.totalLengths == 60 && snapshot.finishWall == .start)
        #expect(snapshot.totalDistance == (try Distance.whole(1_200, .metres)))
        app.deletePlan(snapshot.planId)
        await app.finishWriting()
        #expect(await writer.writes.last == .some(nil))
    }

    @Test("The snapshot is written again at launch, so a lost one comes back")
    func launch() async throws {
        let plan = try DeckFixtures.plan()
        _ = try await AppFixtures.model(
            store: FakeStore(library: Library(plans: [plan], pinnedPlanId: plan.id)), widget: writer)
        #expect(await writer.writes.last??.planId == plan.id)
    }

    @Test("A library that cannot be opened leaves the widget as it is")
    func unopenedLibrary() async throws {
        let store = FakeStore()
        await store.setUnopenedFile(URL(filePath: "/library.corrupt-1.json"))
        _ = try await AppFixtures.model(store: store, widget: writer)
        #expect(await writer.writes.isEmpty)
    }

    @Test("A failed widget write is reported and Try again stores the latest plan")
    func failure() async throws {
        await writer.setFailsWrites(true)
        let app = try await pinned()
        #expect(app.writeFailed)
        await writer.setFailsWrites(false)
        await app.retryWrites()
        #expect(!app.writeFailed)
        #expect(await writer.writes.last??.planId == app.library.pinnedPlanId)
    }
}
