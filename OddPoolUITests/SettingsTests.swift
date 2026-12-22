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
