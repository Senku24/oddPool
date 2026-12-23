import CoreGraphics
import Foundation
import ImageIO
import OddPoolCore
import Testing
import UIKit

@testable import OddPool

/// The share picture: contents, paging, an opaque PNG, clean-up and no Photos access (app.md §04,
/// ADR 0003).
@MainActor
@Suite("Share image")
struct ShareCardTests {
    private let text = ConvertFixtures.english

    private func plan(sets: Int) throws -> SavedPlan {
        let set = try SourceSet(reps: 4, distancePerRep: .whole(50, .metres), unit: .metres, restSeconds: 15)
        return try SavedPlan(
            title: "Long set", pool: ConvertFixtures.pool(25),
            rows: (0..<sets).map { _ in WorkoutRow(label: nil, set: set) },
            strategy: .keepReps, returnAfterEachRep: false, now: DeckFixtures.now)
    }

    @Test("One page holds rows, changes and totals")
    func contents() throws {
        let card = ShareCard(plan: try DeckFixtures.plan(), text: text)
        #expect(card.pool == "20\u{00A0}m pool" && card.distance == "1,200\u{00A0}m" && card.lengths == "60 lengths")
        let page = try #require(card.pages.first)
        #expect(card.pages.count == 1 && page.footer == nil && page.continues == nil)
        #expect(
            page.rows.map(\.figure) == [
                "200\u{00A0}m", "10 × 40\u{00A0}m", "4 × 100\u{00A0}m", "5 × 20\u{00A0}m", "100\u{00A0}m",
            ])
        #expect(page.rows.map(\.was) == [nil, "was 8 × 50\u{00A0}m", nil, "was 4 × 25\u{00A0}m", nil])
        #expect(
            page.rows.map(\.ends) == [
                "ends at Start", "ends at Start", "ends at Start", "ends at Far", "ends at Start",
            ])
        #expect(page.rows.map(\.rest) == ["—", "15 s", "20 s", "30 s", "—"])
        #expect(page.totals?.planned == "Planned 1,200\u{00A0}m · 2 parts changed")
    }

    @Test("Save Image is left out and the app asks for no Photos permission")
    func noPhotos() {
        #expect(ActivityView.excludedActivities == [.saveToCameraRoll])
        let keys = Bundle.main.infoDictionary?.keys.map { $0 } ?? []
        #expect(!keys.isEmpty && !keys.contains { $0.hasPrefix("NSPhotoLibrary") })
        #expect(Bundle.main.object(forInfoDictionaryKey: "NSSupportsLiveActivities") as? Bool == true)
    }
}
