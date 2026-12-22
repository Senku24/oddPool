import XCTest

/// Apple's accessibility audit on every screen, at the standard and the largest text size.
///
/// It checks what the audit measures reliably here: tap areas, missing descriptions and wrong traits.
/// It also flags contrast behind the glass bars, and text size on views that swap layouts or are
/// capped on purpose (design.md §3), so those two are checked by eye on the attached screenshots and
/// in design/tokens/contrast.md.
final class AccessibilityAuditTests: XCTestCase {
    @MainActor
    func testEveryScreenAtStandardText() throws {
        try audit(ScreenTour(app: TestStorage().launch()))
    }

    @MainActor
    func testEveryScreenAtTheLargestText() throws {
        try audit(ScreenTour(app: TestStorage().launch(arguments: TestStorage.largestText)))
    }

    /// In the workout list, Share once shrank to its icon at the largest text size.
    @MainActor
    func testShareKeepsItsWordInAWorkoutAtTheLargestText() throws {
        let app = TestStorage().launch(arguments: TestStorage.largestText)
        app.buttons["Workout"].firstMatch.tap()
        app.reveal(app.buttons["Try the sample"])
        app.buttons["Try the sample"].tap()
        let share = app.buttons["Share"]
        app.reveal(share)
        XCTAssertGreaterThan(share.frame.width, share.frame.height * 2, "Room for the word beside the icon")
    }

    @MainActor
    private func audit(_ tour: ScreenTour) throws {
        // One bad screen should not hide the next.
        continueAfterFailure = true
        try tour.visitEveryScreen { screen in
            let shot = XCTAttachment(screenshot: tour.app.screenshot())
            shot.name = screen
            shot.lifetime = .keepAlways
            add(shot)
            try tour.app.performAccessibilityAudit(for: [.hitRegion, .sufficientElementDescription, .trait]) { issue in
                XCTContext.runActivity(named: "\(screen): \(issue.compactDescription)") { _ in }
                return false
            }
        }
    }
}
