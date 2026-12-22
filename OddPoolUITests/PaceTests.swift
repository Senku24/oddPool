import XCTest

/// Pace: a distance and a time in, a pace out; wrong seconds explained (plan.md P8-01).
final class PaceTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPaceForAStandardSwim() throws {
        let app = TestStorage().launch()
        XCTAssertTrue(app.tabBars.buttons["Pace"].waitForExistence(timeout: 10))
        app.tabBars.buttons["Pace"].tap()
        XCTAssertTrue(app.staticTexts["Enter a distance and a time"].waitForExistence(timeout: 5))

        type("400", in: "Distance", of: app)
        type("8", in: "Minutes", of: app)
        type("75", in: "Seconds", of: app)
        XCTAssertTrue(app.staticTexts["Seconds run from 0 to 59."].waitForExistence(timeout: 5))

        let delete = String(repeating: XCUIKeyboardKey.delete.rawValue, count: 2)
        app.textFields["Seconds"].typeText(delete + "00")
        app.buttons["Done"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["2 minutes per 100 metres"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["24 seconds per length in this pool"].exists)
    }

    @MainActor
    private func type(_ text: String, in field: String, of app: XCUIApplication) {
        app.textFields[field].tap()
        app.textFields[field].typeText(text)
    }
}
