import XCTest

/// Links from the widgets, with the app closed, open, and busy with a sheet (plan.md P7-05).
final class LinkTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLinkToAMissingPlanExplainsItself() throws {
        let app = TestStorage().launch()
        XCTAssertTrue(app.buttons["Save plan"].waitForExistence(timeout: 10))
        tap(try link("deck", UUID().uuidString))
        XCTAssertTrue(app.staticTexts["That plan isn’t here anymore"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.tabBars.buttons["Saved"].isSelected)
    }

    @MainActor
    func testLinkOpensDeckFromAClosedApp() throws {
        let (app, id) = try appWithASavedPlan()
        app.terminate()
        app.open(try link("deck", id))
        XCTAssertTrue(app.buttons["End workout"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testLinkOpensTheOverviewAndThenDeck() throws {
        let (app, id) = try appWithASavedPlan()
        tap(try link("summary", id))
        XCTAssertTrue(app.staticTexts["1 set planned"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Back to last set"].exists)
        app.buttons["Open deck"].firstMatch.tap()
        XCTAssertTrue(app.buttons["End workout"].waitForExistence(timeout: 5))
    }

    /// The Deck covers an open editor, and what was typed is still there afterwards.
    @MainActor
    func testLinkOpensDeckOverAnEditorAndKeepsItsText() throws {
        let (app, id) = try appWithASavedPlan()
        app.buttons.matching(NSPredicate(format: "label CONTAINS '8' AND label CONTAINS '50'")).firstMatch.tap()
        let label = app.textFields["Freestyle"].exists ? app.textFields["Freestyle"] : app.textFields.firstMatch
        XCTAssertTrue(label.waitForExistence(timeout: 5))
        label.tap()
        label.typeText("Kick")
        let typed = try XCTUnwrap(label.value as? String)
        XCTAssertTrue(typed.contains("Kick"))

        tap(try link("deck", id))
        let end = app.buttons["End workout"]
        XCTAssertTrue(end.waitForExistence(timeout: 10))
        XCTAssertTrue(end.isHittable)
        end.tap()
        app.alerts.buttons["End workout"].tap()
        XCTAssertTrue(end.waitForNonExistence(timeout: 5))
        XCTAssertEqual(app.textFields.firstMatch.value as? String, typed)
    }

    /// With nothing to lose, a sheet still must not keep Deck from opening.
    @MainActor
    func testLinkOpensDeckWithSettingsOpen() throws {
        let (app, id) = try appWithASavedPlan()
        app.buttons["Settings"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        tap(try link("deck", id))
        let end = app.buttons["End workout"]
        XCTAssertTrue(end.waitForExistence(timeout: 10))
        XCTAssertTrue(end.isHittable)
    }

    /// Rename is an alert, not a sheet; Deck must open over it too.
    @MainActor
    func testLinkOpensDeckWithTheRenameAlertOpen() throws {
        let (app, id) = try appWithASavedPlan()
        app.tabBars.buttons["Saved"].tap()
        app.buttons.matching(NSPredicate(format: "label CONTAINS 'Keep reps' OR label CONTAINS '320'"))
            .firstMatch.press(forDuration: 1)
        let rename = app.buttons["Rename"]
        XCTAssertTrue(rename.waitForExistence(timeout: 5))
        rename.tap()
        XCTAssertTrue(app.alerts.firstMatch.waitForExistence(timeout: 5))
        tap(try link("deck", id))
        let end = app.buttons["End workout"]
        XCTAssertTrue(end.waitForExistence(timeout: 10))
        XCTAssertTrue(end.isHittable)
    }

    /// Opens a link the way a widget does, with the app still running. `XCUIApplication.open` would
    /// restart the app.
    @MainActor
    private func tap(_ link: URL) {
        XCUIDevice.shared.system.open(link)
        let ask = XCUIApplication(bundleIdentifier: "com.apple.springboard").buttons["Open"]
        if ask.waitForExistence(timeout: 2) { ask.tap() }
    }

    private func link(_ kind: String, _ id: String) throws -> URL {
        try XCTUnwrap(URL(string: "oddpool://\(kind)/\(id)"))
    }

    @MainActor
    private func appWithASavedPlan() throws -> (XCUIApplication, String) {
        let storage = TestStorage()
        let app = storage.launch()
        app.pickKeepReps()
        app.buttons["Save plan"].tap()
        // Pin plan appears once the plan is on disk.
        XCTAssertTrue(app.buttons["Pin plan"].waitForExistence(timeout: 5))
        return (app, try storage.savedPlanId())
    }
}
