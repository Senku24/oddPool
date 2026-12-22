import XCTest

/// Phase 6: Quick to Deck to Summary to the share sheet, without saving first.
final class DeckShareTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// OddPool never asks for Photos access, so the share sheet must not offer Save Image (ADR 0003).
    /// iOS 27 also hides it by itself in an app without a Photos usage string, so this checks the
    /// outcome only; `ShareCardTests` checks our own exclusion.
    @MainActor
    func testShareSheetNeverOffersSaveImage() throws {
        let app = TestStorage().launch()
        openSummary(in: app)

        let backToLastSet = app.buttons["Back to last set"]
        XCTAssertTrue(backToLastSet.waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(backToLastSet.frame.height, 56)

        app.buttons["Share"].firstMatch.tap()
        let changedReps = app.alerts["Share with changed reps?"]
        if changedReps.waitForExistence(timeout: 3) { changedReps.buttons["Share"].tap() }

        let shareImage = app.buttons["Share image"]
        XCTAssertTrue(shareImage.waitForExistence(timeout: 5))
        shareImage.tap()

        let sheet = app.otherElements["ActivityListView"]
        XCTAssertTrue(sheet.waitForExistence(timeout: 15))
        XCTAssertTrue(app.cells["Copy"].waitForExistence(timeout: 10), "The share sheet's actions did not load")
        XCTAssertFalse(app.cells["Save Image"].exists)
    }

    /// Opening Deck is only a look: it closes without a question. Once started, it asks.
    @MainActor
    func testDeckStartsOnlyWithStartWorkout() throws {
        let app = TestStorage().launch()
        app.pickKeepReps()
        app.buttons["Swim"].tap()
        let start = app.buttons["Start workout"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(start.frame.height, 56)
        XCTAssertFalse(app.buttons["End workout"].exists || app.buttons["Done"].exists)
        app.buttons["Close"].tap()
        XCTAssertTrue(start.waitForNonExistence(timeout: 5))
        XCTAssertEqual(app.alerts.count, 0)

        app.swim()
        app.buttons["End workout"].tap()
        XCTAssertTrue(app.alerts["End workout?"].waitForExistence(timeout: 5))
    }

    /// Share is beside Swim, with no save and no Deck first.
    @MainActor
    func testShareFromConvert() throws {
        let app = TestStorage().launch()
        app.pickKeepReps()
        app.buttons["Share"].tap()
        XCTAssertTrue(app.buttons["Share image"].waitForExistence(timeout: 5))
        app.buttons["Close"].firstMatch.tap()
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts["Nothing saved yet"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func openSummary(in app: XCUIApplication) {
        app.pickKeepReps()
        app.swim()
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        done.tap()
    }
}
