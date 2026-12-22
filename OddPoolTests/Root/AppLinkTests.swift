import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// Links from the widgets and the Live Activity (app.md §07, plan.md P7-05).
@MainActor
@Suite("App links")
struct AppLinkTests {
    private let plan: SavedPlan

    init() throws { plan = try DeckFixtures.plan() }

    private func model(host: FakeActivityHost = FakeActivityHost()) async throws -> AppModel {
        try await AppFixtures.model(
            store: FakeStore(library: Library(plans: [plan], pinnedPlanId: plan.id)), host: host)
    }

    private func url(_ link: WorkoutLink) throws -> URL { try #require(link.url) }

    @Test("Every link survives the trip through its URL")
    func roundTrip() throws {
        for link in [WorkoutLink.deck(plan.id), .summary(plan.id), .done(plan.id), .saved] {
            #expect(WorkoutLink(try url(link)) == link)
        }
        for bad in ["oddpool://deck", "oddpool://deck/12", "oddpool://pace/\(plan.id)", "https://deck/\(plan.id)"] {
            #expect(WorkoutLink(try #require(URL(string: bad))) == nil, "\(bad)")
        }
    }

    @Test("A deck link opens the plan at its first set")
    func deck() async throws {
        let app = try await model()
        await app.open(try url(.deck(plan.id)))
        #expect(app.deck.session?.index == 0 && !app.isLinkMissing)
    }

    @Test("A widget's summary link shows the plan without saying it was swum")
    func overview() async throws {
        let host = FakeActivityHost()
        let app = try await model(host: host)
        await app.open(try url(.summary(plan.id)))
        #expect(app.deck.session?.isOverview == true && app.deck.session?.isDone == false)
        app.deck.next()
        app.deck.finishSet(1, of: plan.id)
        #expect(app.deck.session?.isOverview == true, "There is no set to finish")
        app.deck.close()
        await app.deck.finishWriting()
        #expect(app.deck.session == nil && host.events.isEmpty)
    }

    @Test("Swim from the overview opens the first set, ready to start")
    func overviewToDeck() async throws {
        let app = try await model()
        await app.open(try url(.summary(plan.id)))
        await app.open(try url(.deck(plan.id)))
        #expect(app.deck.session?.isOverview == false && app.deck.session?.index == 0)
        #expect(app.deck.session?.isStarted == false)
    }

    @Test("The Lock Screen's done card opens the finished summary, with no second haptic")
    func done() async throws {
        let app = try await model()
        await app.open(try url(.done(plan.id)))
        #expect(app.deck.session?.isDone == true)
    }

    @Test("A link to the workout being swum keeps its place")
    func keepsPlace() async throws {
        let app = try await model()
        app.deck.open(plan)
        app.deck.start()
        app.deck.next()
        for link in [WorkoutLink.deck(plan.id), .summary(plan.id)] {
            await app.open(try url(link))
            #expect(app.deck.session?.index == 1 && app.deck.session?.isOverview == false)
        }
    }

    @Test("A deleted plan or a broken link opens Saved with an explanation, until the tab is left")
    func missing() async throws {
        let app = try await model()
        for bad in [try url(.deck(UUID())), try url(.summary(UUID())), try #require(URL(string: "oddpool://deck/12"))] {
            app.selectedTab = .convert
            #expect(!app.isLinkMissing)
            await app.open(bad)
            #expect(app.deck.session == nil && app.selectedTab == .saved && app.isLinkMissing)
        }
    }

    @Test("The empty widget opens Saved without an explanation")
    func saved() async throws {
        let app = try await model()
        await app.open(try url(.saved))
        #expect(app.selectedTab == .saved && !app.isLinkMissing)
    }

    @Test("The done card opens the workout as it was swum, even after Convert changed")
    func doneAfterChange() async throws {
        let app = try await AppFixtures.model(store: FakeStore(), host: FakeActivityHost())
        app.loadDemo()
        app.openShownWorkout(text: ConvertFixtures.english)
        let swum = try #require(app.deck.session?.plan)
        app.deck.start()
        for _ in swum.sets { app.deck.next() }
        app.deck.close()
        app.convert.update(pool: try ConvertFixtures.pool(25))
        await app.open(try url(.done(swum.id)))
        #expect(app.deck.session?.isDone == true && app.deck.session?.plan == swum)
    }

    @Test("After a relaunch, an unsaved workout's done card opens it without calling it done")
    func doneAfterRelaunch() async throws {
        let app = try await AppFixtures.model(store: FakeStore(), host: FakeActivityHost())
        app.loadDemo()
        let id = try #require(app.workoutToSwim(text: ConvertFixtures.english)?.id)
        await app.open(try url(.done(id)))
        #expect(app.deck.session?.isOverview == true && app.deck.session?.isDone == false)
    }
}
