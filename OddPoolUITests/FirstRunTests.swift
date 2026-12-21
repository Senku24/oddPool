import XCTest

/// The first minute on a new phone (design/onboarding/onboarding-plan.md §8.2): nothing in the way, and
/// each hint once.
final class FirstRunTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func text(_ start: String, in app: XCUIApplication) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", start)).firstMatch
    }

    @MainActor
    func testSampleHintShowsOnceAndStaysDismissed() throws {
        let storage = TestStorage()
        let app = storage.launch()
        XCTAssertTrue(app.buttons["Save plan"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Save plan"].isEnabled)
        XCTAssertEqual(app.alerts.count + app.sheets.count, 0)
        XCTAssertFalse(text("That was the sample", in: app).exists)

        app.pickKeepReps()
        XCTAssertTrue(app.buttons["Save plan"].isEnabled)
        XCTAssertTrue(text("That was the sample", in: app).waitForExistence(timeout: 3))
        let dismiss = app.buttons["Dismiss hint"]
        XCTAssertEqual(app.buttons.matching(identifier: "Dismiss hint").count, 1, "One hint at a time")
        XCTAssertGreaterThanOrEqual(min(dismiss.frame.width, dismiss.frame.height), 44)
        for _ in 0..<3 where !dismiss.isHittable { app.swipeUp(velocity: .slow) }
        dismiss.tap()
        XCTAssertTrue(dismiss.waitForNonExistence(timeout: 3))

        // Leaving the app writes the draft, so the pick is back after a relaunch and the hint is not.
        XCUIDevice.shared.press(.home)
        app.terminate()
        let later = storage.launch()
        XCTAssertTrue(later.buttons["Save plan"].waitForExistence(timeout: 10))
        XCTAssertTrue(later.buttons["Save plan"].isEnabled)
        XCTAssertFalse(text("That was the sample", in: later).exists)
    }

    @MainActor
    func testFirstPinShowsTheWidgetSteps() throws {
        let app = TestStorage().launch()
        app.pickKeepReps()
        app.buttons["Save plan"].tap()
        let pin = app.buttons["Pin plan"]
        XCTAssertTrue(pin.waitForExistence(timeout: 5))
        pin.tap()
        XCTAssertTrue(app.staticTexts["Pinned to widgets"].waitForExistence(timeout: 5))
        XCTAssertTrue(text("3, Choose OddPool", in: app).exists || app.staticTexts["Choose OddPool."].exists)
        app.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Pinned to widgets"].waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Pinned"].exists)

        app.tabBars.buttons["Saved"].tap()
        let hint = text("Touch and hold a workout", in: app)
        XCTAssertTrue(hint.waitForExistence(timeout: 5))
        app.tabBars.buttons["Convert"].tap()
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.buttons["Open deck"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(hint.exists)
    }
}
