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
        let app = TestStorage().launch()
        let match = app.button(startingWith: "Match distance")
        XCTAssertTrue(match.waitForExistence(timeout: 15))
        hideHint(in: app)
        take("01-pool")

        match.tap()
        take("02-strategies")

        app.buttons["Workout"].firstMatch.tap()
        let sample = app.buttons["Try the sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 5))
        app.reveal(sample)
        sample.tap()
        XCTAssertTrue(sample.waitForNonExistence(timeout: 5))
        hideHint(in: app)
        take("03-walls")

        for _ in 0..<3 { app.swipeUp() }
        let deck = app.button(startingWith: "Open deck")
        app.reveal(deck)
        deck.tap()
        XCTAssertTrue(app.buttons["Next set"].waitForExistence(timeout: 5))
        XCUIDevice.shared.appearance = .dark
        defer { XCUIDevice.shared.appearance = .light }
        app.buttons["Next set"].tap()
        take("04-deck")
    }

    @MainActor
    private func hideHint(in app: XCUIApplication) {
        let close = app.buttons["Dismiss hint"]
        if close.waitForExistence(timeout: 3), close.isHittable { close.tap() }
    }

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
