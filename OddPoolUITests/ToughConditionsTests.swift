import XCTest

/// The QA matrix rows that need the whole app (plan.md §10.3): other countries' decimals, Deck on its
/// side, quick changes, leaving part-way, damaged files and a full disk.
final class ToughConditionsTests: XCTestCase {
    @MainActor
    func testGermanAndFrenchNumbers() throws {
        let german = TestStorage().launch(arguments: TestStorage.region("de_DE"))
        german.button(startingWith: "Pool,").tap()
        german.buttons["Add a custom pool"].tap()
        let length = german.textFields["Pool length"]
        XCTAssertTrue(length.waitForExistence(timeout: 5))
        length.tap()
        length.typeText("33,3")
        german.buttons["Add"].tap()
        XCTAssertTrue(german.buttons["33,3 metres"].waitForExistence(timeout: 5))
        german.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(german.buttons["Pool, 33,3 metres"].waitForExistence(timeout: 5))
        german.terminate()

        let french = TestStorage().launch(arguments: TestStorage.region("fr_FR"))
        french.button(startingWith: "Pool,").tap()
        french.buttons["Add a custom pool"].tap()
        XCTAssertTrue(french.textFields["Pool length"].waitForExistence(timeout: 5))
        french.textFields["Pool length"].tap()
        french.textFields["Pool length"].typeText("12,5")
        french.buttons["Add"].tap()
        XCTAssertTrue(french.buttons["12,5 metres"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testDeckOnItsSide() throws {
        let app = TestStorage().launch()
        app.pickKeepReps()
        let deck = app.button(startingWith: "Open deck")
        app.reveal(deck)
        deck.tap()
        XCTAssertTrue(app.buttons["End workout"].waitForExistence(timeout: 5))
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        let isWide = NSPredicate { _, _ in app.frame.width > app.frame.height }
        XCTAssertEqual(XCTWaiter.wait(for: [expectation(for: isWide, evaluatedWith: nil)], timeout: 5), .completed)
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "Deck, landscape"
        shot.lifetime = .keepAlways
        add(shot)
        XCTAssertTrue(done.isHittable && app.buttons["End workout"].isHittable)
        XCTAssertGreaterThanOrEqual(done.frame.height, 56)
        done.tap()
        XCTAssertTrue(app.buttons["Back to last set"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testQuickChangesEndOnTheLastOneAndSurviveARelaunch() throws {
        let storage = TestStorage()
        let app = storage.launch()
        app.pickKeepReps()
        let keep = app.button(startingWith: "Keep reps")
        let match = app.button(startingWith: "Match distance")
        for _ in 0..<5 {
            match.tap()
            keep.tap()
        }
        match.tap()
        XCTAssertTrue(match.wait(for: \.isSelected, toEqual: true, timeout: 5))
        XCTAssertFalse(keep.isSelected)

        // Closed with an editor open: the plan as it was stays; the unfinished edit was never applied.
        for _ in 0..<4 { app.swipeDown(velocity: .fast) }
        app.button(startingWith: "8 times").tap()
        let reps = app.textFields["Reps"]
        XCTAssertTrue(reps.waitForExistence(timeout: 5))
        reps.tap()
        reps.typeText("1")
        XCUIDevice.shared.press(.home)
        app.terminate()

        let later = storage.launch()
        XCTAssertTrue(later.button(startingWith: "8 times 50 metres").waitForExistence(timeout: 10))
        XCTAssertTrue(later.button(startingWith: "Match distance").isSelected)
    }

    @MainActor
    func testADamagedFileIsKeptAndExplained() throws {
        let storage = TestStorage()
        try FileManager.default.createDirectory(at: storage.directory, withIntermediateDirectories: true)
        let damaged = Data("{ \"schemaVersion\": 1, \"plans\": [".utf8)
        try damaged.write(to: storage.directory.appending(path: "library.json"))

        let app = storage.launch()
        XCTAssertTrue(app.tabBars.buttons["Saved"].waitForExistence(timeout: 10))
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.staticTexts["Saved workouts couldn’t be opened"].waitForExistence(timeout: 5))
        let kept = try FileManager.default.contentsOfDirectory(at: storage.directory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix("library.corrupt-") }
        XCTAssertEqual(try kept.map { try Data(contentsOf: $0) }, [damaged])
    }

    /// A folder that takes no writes stands in for a full disk.
    @MainActor
    func testAFailedSaveKeepsThePlanAndCanBeTriedAgain() throws {
        let storage = TestStorage()
        let app = storage.launch()
        app.pickKeepReps()
        XCTAssertTrue(app.buttons["Save plan"].wait(for: \.isEnabled, toEqual: true, timeout: 5))
        try FileManager.default.createDirectory(at: storage.directory, withIntermediateDirectories: true)
        let path = storage.directory.path
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: path)
        addTeardownBlock { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: path) }
        app.buttons["Save plan"].tap()
        app.tabBars.buttons["Saved"].tap()
        let retry = app.buttons["Try again"]
        XCTAssertTrue(retry.waitForExistence(timeout: 5))
        XCTAssertTrue(app.button(startingWith: "Sample workout").exists)

        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: path)
        retry.tap()
        XCTAssertTrue(retry.waitForNonExistence(timeout: 5))
        XCTAssertFalse(try storage.savedPlanId().isEmpty)
    }
}
