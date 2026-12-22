import XCTest

/// Settings: privacy inside the app, default units, and erasing everything (plan.md P8-02).
final class SettingsTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPrivacyIsReadableInTheApp() throws {
        let app = TestStorage().launch()
        openSettings(app)
        scroll(app, to: app.buttons["Privacy"])
        app.buttons["Privacy"].tap()
        XCTAssertTrue(app.staticTexts["OddPool collects no data"].waitForExistence(timeout: 5))
    }

    /// The owner's address is behind the button, never on a screen (Guideline 1.5 asks for a way to get
    /// in touch, not for the address). The Simulator has no mail app, so the fallback shows here.
    @MainActor
    func testSupportNeverShowsTheAddress() throws {
        let app = TestStorage().launch()
        openSettings(app)
        let support = app.buttons["Email support"]
        scroll(app, to: support)
        XCTAssertFalse(showsAnAddress(app))
        support.tap()
        let alert = app.alerts["No mail app is set up"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        XCTAssertTrue(alert.buttons["Open support page"].exists)
        XCTAssertFalse(showsAnAddress(app))
        alert.buttons["Close"].tap()

        app.swipeDown()
        scroll(app, to: app.buttons["Privacy"])
        app.buttons["Privacy"].tap()
        XCTAssertTrue(app.staticTexts["OddPool collects no data"].waitForExistence(timeout: 5))
        XCTAssertFalse(showsAnAddress(app))
        scroll(app, to: app.descendants(matching: .any)["Read the full policy"].firstMatch)
    }

    @MainActor
    private func showsAnAddress(_ app: XCUIApplication) -> Bool {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS '@' OR value CONTAINS '@'"))
            .firstMatch.exists
    }

    @MainActor
    func testDefaultUnitReachesPace() throws {
        let app = TestStorage().launch()
        openSettings(app)
        app.segmentedControls.buttons["Yards"].tap()
        XCTAssertTrue(app.staticTexts["New pools and workouts start in yards."].waitForExistence(timeout: 5))
        app.navigationBars["Settings"].buttons["Done"].tap()
        app.tabBars.buttons["Pace"].tap()
        XCTAssertTrue(app.segmentedControls.buttons["Yards"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.segmentedControls.buttons["Yards"].isSelected)
    }

    @MainActor
    func testEraseAllDataBringsBackAFirstLaunch() throws {
        let app = TestStorage().launch()
        app.pickKeepReps()
        app.buttons["Save plan"].tap()
        XCTAssertTrue(app.buttons["Pin plan"].waitForExistence(timeout: 10))

        openSettings(app)
        scroll(app, to: app.buttons["Erase all data"])
        app.buttons["Erase all data"].tap()
        let alert = app.alerts["Erase all data?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Erase"].tap()

        XCTAssertTrue(app.navigationBars["Settings"].waitForNonExistence(timeout: 10))
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts["Nothing saved yet"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func openSettings(_ app: XCUIApplication) {
        let settings = app.buttons["Settings"].firstMatch
        XCTAssertTrue(settings.waitForExistence(timeout: 10))
        settings.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func scroll(_ app: XCUIApplication, to element: XCUIElement) {
        for _ in 0..<6 where !(element.exists && element.isHittable) { app.swipeUp() }
        XCTAssertTrue(element.isHittable)
    }
}
