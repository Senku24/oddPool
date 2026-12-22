import XCTest

/// Launch time to the first frame (under 400 ms) and dropped frames (plan.md P9-04). Only a run on an
/// iPhone counts; the Simulator shows whether a change made it slower.
final class PerformanceTests: XCTestCase {
    @MainActor
    func testLaunchTime() {
        let storage = TestStorage()
        measure(metrics: [XCTApplicationLaunchMetric()]) { _ = storage.launch() }
    }

    /// Each choice makes Flip swim the lane again.
    @MainActor
    func testTheLaneAnimationIsSmooth() throws {
        guard #available(iOS 26, *) else { throw XCTSkip("Dropped frames need iOS 26") }
        let app = TestStorage().launch()
        app.pickKeepReps()
        let choices = ["Match distance", "Keep reps"].map(app.button(startingWith:))
        measure(metrics: [XCTHitchMetric(application: app)]) {
            for choice in choices {
                choice.tap()
                Thread.sleep(forTimeInterval: 2)
            }
        }
    }

    @MainActor
    func testScrollingAWorkoutIsSmooth() throws {
        guard #available(iOS 26, *) else { throw XCTSkip("Dropped frames need iOS 26") }
        let app = TestStorage().launch()
        app.buttons["Workout"].firstMatch.tap()
        let sample = app.buttons["Try the sample"]
        XCTAssertTrue(sample.waitForExistence(timeout: 5))
        app.reveal(sample)
        sample.tap()
        measure(metrics: [XCTHitchMetric(application: app)]) {
            app.swipeUp(velocity: .fast)
            app.swipeDown(velocity: .fast)
        }
    }

    @MainActor
    func testPullingTheRopeIsSmooth() throws {
        guard #available(iOS 26, *) else { throw XCTSkip("Dropped frames need iOS 26") }
        let app = TestStorage().launch()
        app.tabBars.buttons["Pace"].tap()
        let rope = app.otherElements["Distance"]
        XCTAssertTrue(rope.waitForExistence(timeout: 10))
        measure(metrics: [XCTHitchMetric(application: app)]) {
            rope.swipeLeft(velocity: .fast)
            rope.swipeRight(velocity: .fast)
        }
    }
}
