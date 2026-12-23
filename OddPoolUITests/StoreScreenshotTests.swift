import XCTest

/// The App Store pictures, taken from the real app (Guideline 2.3.3). scripts/store-screenshots.sh runs
/// this and puts each picture in its frame. The rest of the suite skips it.
final class StoreScreenshotTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["ODDPOOL_STORE_SHOTS"] == "1", "Only for scripts/store-screenshots.sh")
    }

    @MainActor
    func testTakeStoreScreenshots() throws {
        let app = try TestStorage().launch(draft: Self.workout)
        let distance = app.button(startingWith: "Keep 400")
        XCTAssertTrue(distance.waitForExistence(timeout: 15))
        take("01-pool")

        distance.tap()
        take("02-strategies")

        app.buttons["Workout"].firstMatch.tap()
        let start = app.buttons["Start workout"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        take("03-walls")

        start.tap()
        let next = app.buttons["Next part"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCUIDevice.shared.appearance = .dark
        defer { XCUIDevice.shared.appearance = .light }
        next.tap()
        take("04-deck")
    }

    /// The workout of app.md §03 for a 20 m pool, as the app stores it (docs/data/schema.md). It opens on Quick.
    private static let workout: String = {
        func row(_ label: String, _ reps: Int, _ metres: Int, _ rest: Int) -> String {
            """
            {"id":"\(UUID().uuidString)","label":"\(label)","reps":\(reps),"distance":{"ticks":\(metres * 300_000)},\
            "restSeconds":\(rest),"unit":"m"}
            """
        }
        let freestyle = row("Freestyle", 8, 50, 15)
        let rows = [
            row("Warm-up", 1, 200, 0), freestyle, row("Backstroke", 4, 100, 20), row("Sprint", 4, 25, 30),
            row("Easy", 1, 100, 0),
        ]
        return """
            {"schemaVersion":2,"mode":"quick","isEdited":true,"returnAfterEachRep":false,\
            "pool":{"length":{"ticks":6000000},"unit":"m"},"quick":{"isSample":false,"row":\(freestyle)},\
            "workout":{"isSample":false,"strategy":"matchDistance","rows":[\(rows.joined(separator: ","))]}}
            """
    }()

    /// Waits for Flip to finish the swim first.
    @MainActor
    private func take(_ name: String) {
        Thread.sleep(forTimeInterval: 4)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
