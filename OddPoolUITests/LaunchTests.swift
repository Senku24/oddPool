import XCTest

/// Phase 2 exit check: the app launches to the three native tabs with a Settings button.
final class LaunchTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunchShowsThreeTabsAndSettings() throws {
        let app = XCUIApplication()
        app.launch()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 10))
        for name in ["Convert", "Saved", "Pace"] {
            XCTAssertTrue(tabBar.buttons[name].exists, "Missing tab \(name)")
        }

        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
    }
}
