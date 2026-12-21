import XCTest

/// Storage of its own for one test, empty at first (App/Root/LaunchStorage.swift).
struct TestStorage {
    let directory = URL.temporaryDirectory.appending(path: "OddPool-\(UUID().uuidString)")

    @MainActor
    func launch() -> XCUIApplication {
        let app = XCUIApplication()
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
}
