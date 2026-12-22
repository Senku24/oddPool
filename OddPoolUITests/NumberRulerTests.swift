import XCTest

/// Numbers set by pulling the lane rope, with no typing (design.md §5 NumberField).
final class NumberRulerTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testPullingTheRopeSetsTheNumber() throws {
        let app = TestStorage().launch()
        app.tabBars.buttons["Pace"].tap()
        let ruler = app.otherElements["Distance"]
        XCTAssertTrue(ruler.waitForExistence(timeout: 10))
        XCTAssertEqual(ruler.value as? String, "Not set")

        pull(ruler, from: 0.8, to: 0.3)
        let field = app.textFields["Distance"]
        let distance = try XCTUnwrap(Int((field.value as? String ?? "").filter(\.isNumber)))
        XCTAssertGreaterThan(distance, 100)
        XCTAssertEqual(distance % 25, 0)
        XCTAssertEqual((ruler.value as? String)?.hasSuffix("metres"), true)
        XCTAssertFalse(app.keyboards.firstMatch.exists)
    }

    @MainActor
    func testScrollingPastARulerKeepsATypedNumber() throws {
        let app = TestStorage().launch()
        app.tabBars.buttons["Pace"].tap()
        let field = app.textFields["Distance"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("33.3")
        app.buttons["Done"].tap()

        let ruler = app.otherElements["Distance"]
        let start = ruler.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 2, dy: -120)))
        XCTAssertEqual(field.value as? String, "33.3")
    }

    @MainActor
    private func pull(_ ruler: XCUIElement, from: CGFloat, to: CGFloat) {
        ruler.coordinate(withNormalizedOffset: CGVector(dx: from, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: ruler.coordinate(withNormalizedOffset: CGVector(dx: to, dy: 0.5)))
    }
}
