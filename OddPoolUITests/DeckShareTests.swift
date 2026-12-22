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

    @MainActor
    private func openSummary(in app: XCUIApplication) {
        app.pickKeepReps()
        let openDeck = app.button(startingWith: "Open deck")
        app.reveal(openDeck)
        openDeck.tap()

        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        done.tap()
    }
}
