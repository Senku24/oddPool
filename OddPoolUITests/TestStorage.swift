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

    /// The newest saved plan, read from the file the app wrote.
    func savedPlanId() throws -> String {
        struct Library: Decodable {
            struct Plan: Decodable { let id: String }
            let plans: [Plan]
        }
        let data = try Data(contentsOf: directory.appending(path: "library.json"))
        return try XCTUnwrap(JSONDecoder().decode(Library.self, from: data).plans.first?.id)
    }
}

extension XCUIApplication {
    @MainActor
    func pickKeepReps() {
        let panel = buttons.matching(NSPredicate(format: "label BEGINSWITH 'Keep reps'")).firstMatch
        XCTAssertTrue(panel.waitForExistence(timeout: 10))
        // On a small phone the panel's middle starts behind the bottom bar, where a tap adds a set.
        let bar = buttons["Add a set"]
        for _ in 0..<3 where panel.frame.midY > bar.frame.minY { swipeUp(velocity: .slow) }
        XCTAssertLessThan(panel.frame.midY, bar.frame.minY)
        panel.tap()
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
