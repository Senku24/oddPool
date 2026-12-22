import XCTest

/// Walks through every screen of a first launch, stopping at each one.
@MainActor
struct ScreenTour {
    let app: XCUIApplication

    func visitEveryScreen(_ stop: (_ screen: String) throws -> Void) throws {
        XCTAssertTrue(app.tabBars.buttons["Convert"].waitForExistence(timeout: 15))
        try visitQuick(stop)
        try visitSetEditor(stop)
        try visitPools(stop)
        try visitWorkout(stop)
        try visitDeck(stop)
        try visitPace(stop)
        try visitSettings(stop)
    }

    private func visitQuick(_ stop: (String) throws -> Void) throws {
        try stop("01 Quick, first launch")
        app.pickKeepReps()
        settle()
        try stop("02 Quick, picked")
        for _ in 0..<3 { app.swipeUp() }
        app.reveal(app.buttons["Add a set"])
        try stop("03 Quick, bottom")
        app.savePlan()
        app.pinPlan("Sample workout")
        settle()
        try stop("04 Pin done")
        app.reveal(app.buttons["Done"].firstMatch)
        app.buttons["Done"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Pinned to widgets"].waitForNonExistence(timeout: 5))
        app.tabBars.buttons["Convert"].tap()
    }

    private func visitSetEditor(_ stop: (String) throws -> Void) throws {
        scrollToTop()
        app.button(startingWith: "8 times").tap()
        XCTAssertTrue(app.textFields["Distance per rep"].waitForExistence(timeout: 5))
        try stop("05 Set editor")
        app.swipeUp()
        try stop("06 Set editor, bottom")
        app.buttons["Cancel"].firstMatch.tap()
    }

    private func visitPools(_ stop: (String) throws -> Void) throws {
        app.button(startingWith: "Pool,").tap()
        let custom = app.buttons["Add a custom pool"]
        XCTAssertTrue(custom.waitForExistence(timeout: 5))
        try stop("07 Pools")
        app.reveal(custom)
        custom.tap()
        let third = app.buttons["33⅓ metres"]
        XCTAssertTrue(third.waitForExistence(timeout: 5))
        app.reveal(third)
        third.tap()
        settle()
        try stop("08 Custom pool")
        app.buttons["Add"].tap()
        XCTAssertTrue(custom.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Delete 33⅓ metres"].exists)
        try stop("09 Pools with own")
        app.buttons["Cancel"].firstMatch.tap()
    }

    private func visitWorkout(_ stop: (String) throws -> Void) throws {
        app.buttons["Workout"].firstMatch.tap()
        let sample = app.buttons["Try the sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 5))
        try stop("10 Workout, empty")
        app.reveal(sample)
        sample.tap()
        XCTAssertTrue(sample.waitForNonExistence(timeout: 5))
        try stop("11 Workout")
        // To the end: before that, the button can be behind the bottom bar.
        for _ in 0..<3 { app.swipeUp() }
        app.reveal(app.buttons["Swim"])
        try stop("12 Workout, bottom")
    }

    private func visitDeck(_ stop: (String) throws -> Void) throws {
        app.buttons["Swim"].tap()
        let start = app.buttons["Start workout"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        settle()
        try stop("13 Deck, ready")
        start.tap()
        XCTAssertTrue(app.buttons["End workout"].waitForExistence(timeout: 5))
        settle()
        try stop("13 Deck")
        while !app.buttons["Done"].exists { app.buttons["Next set"].tap() }
        settle()
        try stop("14 Deck, last")
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["Back to last set"].waitForExistence(timeout: 5))
        settle(seconds: 2)
        try stop("15 Summary")
        app.reveal(app.buttons["Share"].firstMatch)
        app.buttons["Share"].firstMatch.tap()
        let confirm = app.alerts.buttons["Share"]
        if confirm.waitForExistence(timeout: 3) { confirm.tap() }
        XCTAssertTrue(app.buttons["Share image"].waitForExistence(timeout: 5))
        try stop("16 Share")
        app.buttons["Close"].firstMatch.tap()
        app.reveal(app.buttons["Done"].firstMatch)
        app.buttons["Done"].firstMatch.tap()
        app.tabBars.buttons["Saved"].tap()
        XCTAssertTrue(app.button(startingWith: "Sample workout, Pinned").waitForExistence(timeout: 5))
        try stop("17 Saved")
    }

    private func visitPace(_ stop: (String) throws -> Void) throws {
        app.tabBars.buttons["Pace"].tap()
        try stop("18 Pace, empty")
        app.enter("400", in: "Distance")
        app.enter("8", in: "Minutes")
        app.enter("75", in: "Seconds")
        XCTAssertTrue(app.staticTexts["Seconds run from 0 to 59."].waitForExistence(timeout: 5))
        try stop("19 Pace, error")
        app.enter(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 2) + "00", in: "Seconds")
        app.swipeUp()
        try stop("20 Pace, result")
    }

    private func visitSettings(_ stop: (String) throws -> Void) throws {
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        try stop("21 Settings")
        app.swipeUp()
        try stop("22 Settings, middle")
        app.reveal(app.buttons["Privacy"])
        app.buttons["Privacy"].tap()
        XCTAssertTrue(app.staticTexts["OddPool collects no data"].waitForExistence(timeout: 5))
        try stop("23 Privacy")
    }

    private func scrollToTop() {
        for _ in 0..<6 { app.swipeDown(velocity: .fast) }
    }

    /// Lets an animation end, so the screenshot shows the screen at rest.
    private func settle(seconds: TimeInterval = 1) {
        _ = XCTWaiter.wait(for: [XCTestExpectation()], timeout: seconds)
    }
}
