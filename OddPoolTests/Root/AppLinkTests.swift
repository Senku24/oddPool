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
}
