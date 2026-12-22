import XCTest

/// Storage of its own for one test, empty at first (App/Root/LaunchStorage.swift).
struct TestStorage {
    let directory = URL.temporaryDirectory.appending(path: "OddPool-\(UUID().uuidString)")

    static let largestText = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]

    /// Another country's numbers, with the app still in English.
    static func region(_ locale: String) -> [String] { ["-AppleLocale", locale] }

    @MainActor
    func launch(arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launchEnvironment["ODDPOOL_TEST_STORAGE"] = directory.path
        app.launch()
        return app
    }

    /// The newest saved plan, read from the file the app wrote. Waits for the write.
    @MainActor
    func savedPlanId() throws -> String {
        struct Library: Decodable {
            struct Plan: Decodable { let id: String }
            let plans: [Plan]
        }
        let file = directory.appending(path: "library.json")
        for _ in 0..<50 where !FileManager.default.fileExists(atPath: file.path) {
            _ = XCTWaiter.wait(for: [XCTestExpectation()], timeout: 0.1)
        }
        let data = try Data(contentsOf: file)
        return try XCTUnwrap(JSONDecoder().decode(Library.self, from: data).plans.first?.id)
    }
}

extension XCUIApplication {
    @MainActor
    func pickKeepReps() {
        let panel = buttons.matching(NSPredicate(format: "label BEGINSWITH 'Keep reps'")).firstMatch
        XCTAssertTrue(panel.waitForExistence(timeout: 10))
        // On a small phone the panel's middle starts behind the bottom bar, where a tap opens Deck.
        let bar = buttons["Swim"]
        for _ in 0..<3 where panel.frame.midY > bar.frame.minY { swipeUp(velocity: .slow) }
        XCTAssertLessThan(panel.frame.midY, bar.frame.minY)
        panel.tap()
    }

    /// "Save plan" in Convert's "…" menu.
    @MainActor
    func savePlan() {
        buttons["More actions"].tap()
        let save = buttons["Save plan"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertTrue(save.isEnabled)
        save.tap()
        XCTAssertTrue(save.waitForNonExistence(timeout: 5))
    }

    /// Pins the plan of this name in Saved. Ends on the sheet with the widget steps.
    @MainActor
    func pinPlan(_ title: String) {
        tabBars.buttons["Saved"].tap()
        let more = buttons["More actions for \(title)"]
        XCTAssertTrue(more.waitForExistence(timeout: 5))
        more.tap()
        let pin = buttons["Pin plan"]
        XCTAssertTrue(pin.waitForExistence(timeout: 5))
        pin.tap()
        XCTAssertTrue(staticTexts["Pinned to widgets"].waitForExistence(timeout: 10))
    }

    /// Opens what Convert shows in Deck and starts it.
    @MainActor
    func swim() {
        reveal(buttons["Swim"])
        buttons["Swim"].tap()
        let start = buttons["Start workout"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()
        XCTAssertTrue(buttons["End workout"].waitForExistence(timeout: 5))
    }

    @MainActor
    func button(startingWith start: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "label BEGINSWITH %@", start)).firstMatch
    }

    /// Scrolls down until `element` can be tapped.
    @MainActor
    func reveal(_ element: XCUIElement) {
        for _ in 0..<15 where !(element.exists && element.isHittable) { swipeUp(velocity: .slow) }
        XCTAssertTrue(element.exists && element.isHittable, "\(element) cannot be reached")
    }

    /// Types into a number field and puts the keyboard away, so it does not cover the next field.
    @MainActor
    func enter(_ text: String, in field: String) {
        reveal(textFields[field])
        textFields[field].tap()
        textFields[field].typeText(text)
        guard keyboards.firstMatch.waitForExistence(timeout: 2) else { return }
        let done = buttons["Done"].firstMatch
        XCTAssertTrue(done.wait(for: \.isHittable, toEqual: true, timeout: 5))
        done.tap()
        XCTAssertTrue(keyboards.firstMatch.waitForNonExistence(timeout: 5))
    }
}
