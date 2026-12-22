import XCTest

/// Storage of its own for one test, empty at first (App/Root/LaunchStorage.swift).
struct TestStorage {
    let directory = URL.temporaryDirectory.appending(path: "OddPool-\(UUID().uuidString)")

    @MainActor
    func launch(arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launchEnvironment["ODDPOOL_TEST_STORAGE"] = directory.path
        app.launch()
        return app
    }

}

extension XCUIApplication {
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

}
