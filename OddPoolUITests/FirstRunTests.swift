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
        XCTAssertTrue(app.buttons["Swim"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Swim"].isEnabled || app.buttons["Share"].isEnabled)
        XCTAssertEqual(app.alerts.count + app.sheets.count, 0)
        XCTAssertFalse(text("That was the sample", in: app).exists)

        app.pickKeepReps()
        XCTAssertTrue(app.buttons["Swim"].isEnabled && app.buttons["Share"].isEnabled)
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
        XCTAssertTrue(later.buttons["Swim"].waitForExistence(timeout: 10))
        XCTAssertTrue(later.buttons["Swim"].isEnabled)
        XCTAssertFalse(text("That was the sample", in: later).exists)
    }

    @MainActor
    func testFirstPinShowsTheWidgetSteps() throws {
        let app = TestStorage().launch()
        app.pickKeepReps()
        app.savePlan()
        app.tabBars.buttons["Saved"].tap()
        let hint = text("Tap … on a workout", in: app)
        XCTAssertTrue(hint.waitForExistence(timeout: 5))
        app.pinPlan("Sample workout")
        XCTAssertTrue(text("3, Choose OddPool", in: app).exists || app.staticTexts["Choose OddPool."].exists)
        app.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Pinned to widgets"].waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.button(startingWith: "Sample workout, Pinned").waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Swim"].firstMatch.exists)
        XCTAssertFalse(hint.exists, "Using the menu shows the swimmer found it")
    }

    /// "…" on Convert starts over without losing the old workout by accident.
    @MainActor
    func testNewWorkoutCanBeUndone() throws {
        let app = TestStorage().launch()
        app.buttons["Workout"].firstMatch.tap()
        let sample = app.buttons["Try the sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 10))
        sample.tap()
        let warmUp = app.button(startingWith: "Warm-up")
        XCTAssertTrue(warmUp.waitForExistence(timeout: 5))

        app.buttons["More actions"].tap()
        app.buttons["New workout"].tap()
        XCTAssertTrue(app.staticTexts["No sets yet"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Pool, 20 metres"].exists)
        app.buttons["Undo"].tap()
        XCTAssertTrue(warmUp.waitForExistence(timeout: 5))
    }
}
