import XCTest

/// Storage of its own for one run (App/Root/LaunchStorage.swift).
struct TestStorage {
    let directory = URL.temporaryDirectory.appending(path: "OddPool-\(UUID().uuidString)")

    /// Starts the app with `draft` as its `draft.json`, so it opens on that workout without the walkthrough.
    @MainActor
    func launch(draft: String) throws -> XCUIApplication {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(draft.utf8).write(to: directory.appending(path: "draft.json"))
        let app = XCUIApplication()
        app.launchEnvironment["ODDPOOL_TEST_STORAGE"] = directory.path
        app.launch()
        return app
    }
}

extension XCUIApplication {
    @MainActor
    func button(startingWith start: String) -> XCUIElement {
        buttons.matching(NSPredicate(format: "label BEGINSWITH %@", start)).firstMatch
    }
}
