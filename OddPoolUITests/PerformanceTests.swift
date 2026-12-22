import XCTest

/// Launch time to the first frame (plan.md P9-04: under 400 ms). Only a run on an iPhone counts; the
/// Simulator shows whether a change made it slower.
final class PerformanceTests: XCTestCase {
    @MainActor
    func testLaunchTime() {
        let storage = TestStorage()
        measure(metrics: [XCTApplicationLaunchMetric()]) { _ = storage.launch() }
    }
}
