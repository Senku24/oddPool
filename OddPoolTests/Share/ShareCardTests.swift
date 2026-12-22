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
        #expect(card.pages.count == 1 && page.footer == "Page 1 of 1" && page.continues == nil)
        #expect(page.rows.map(\.figure) == ["1 × 10", "10 × 2", "4 × 5", "5 × 1", "1 × 5"])
        #expect(page.rows.map(\.was) == [nil, "was 8 × 50\u{00A0}m", nil, "was 4 × 25\u{00A0}m", nil])
        #expect(page.rows.map(\.ends) == ["ends Start", "ends Start", "ends Start", "ends Far", "ends Start"])
        #expect(page.rows.map(\.rest) == ["—", "15 s", "20 s", "30 s", "—"])
        #expect(page.totals?.planned == "Planned 1,200\u{00A0}m · 2 sets changed")
    }

    @Test("Pages split between sets, nine at a time, with totals on the last", arguments: [1, 9, 10, 18, 30])
    func pages(count: Int) throws {
        let card = ShareCard(plan: try plan(sets: count), text: text)
        #expect(card.pages.count == (count + 8) / 9)
        #expect(card.pages.flatMap(\.rows).map(\.id) == Array(1...count))
        #expect(card.pages.allSatisfy { $0.rows.count <= 9 && !$0.rows.isEmpty })
        #expect(card.pages.map { $0.totals != nil } == card.pages.map { $0.id == card.pages.count })
    }

    @Test("Pages are 1080 px wide, equally tall and opaque; clean-up leaves nothing")
    func export() throws {
        let folder = URL.temporaryDirectory.appending(path: "ShareTests-\(UUID().uuidString)")
        let images = try #require(ShareCardRenderer.images(of: ShareCard(plan: plan(sets: 12), text: text)))
        #expect(images.map(\.width) == [1080, 1080] && images[0].height == images[1].height)
        let files = try ShareCardRenderer.write(images, to: folder)
        #expect(files.map(\.lastPathComponent) == ["OddPool workout 1.png", "OddPool workout 2.png"])
        for file in files {
            let source = try #require(CGImageSourceCreateWithURL(file as CFURL, nil))
            let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
            #expect([.none, .noneSkipFirst, .noneSkipLast].contains(image.alphaInfo))
        }
        ShareCardRenderer.cleanUp(folder)
        #expect(!FileManager.default.fileExists(atPath: folder.path))
    }

    @Test("Save Image is left out and the app asks for no Photos permission")
    func noPhotos() {
        #expect(ActivityView.excludedActivities == [.saveToCameraRoll])
        let keys = Bundle.main.infoDictionary?.keys.map { $0 } ?? []
        #expect(!keys.isEmpty && !keys.contains { $0.hasPrefix("NSPhotoLibrary") })
        #expect(Bundle.main.object(forInfoDictionaryKey: "NSSupportsLiveActivities") as? Bool == true)
    }

    @Test("One rep shows no rest in the picture")
    func oneRepHasNoRest() throws {
        let plan = try SavedPlan(
            title: "One", pool: ConvertFixtures.pool(20),
            rows: [WorkoutRow(label: nil, set: ConvertFixtures.set(reps: 1, metres: 100, rest: 30))],
            strategy: .keepReps, returnAfterEachRep: false, now: DeckFixtures.now)
        #expect(ShareCard(plan: plan, text: ConvertFixtures.english).pages[0].rows[0].rest == "—")
    }

    @Test("In a yard pool, the picture says yards to swim and metres as planned")
    func poolUnit() throws {
        let card = ShareCard(plan: try DeckFixtures.yardPoolPlan(), text: text)
        #expect(card.distance == "1,000\u{00A0}yd")
        let page = try #require(card.pages.first)
        #expect(page.rows[0].distance == "800\u{00A0}yd" && page.rows[0].each == "100\u{00A0}yd each")
        #expect(page.rows[0].was == "was 8 × 100\u{00A0}m")
        #expect(page.totals?.planned == "Planned 1,000\u{00A0}m · 2 sets changed")
    }
}
