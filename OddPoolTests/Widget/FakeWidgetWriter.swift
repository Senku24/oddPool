import OddPoolCore

@testable import OddPool

/// Records what the widget would read.
actor FakeWidgetWriter: WidgetSnapshotWriting {
    private(set) var writes: [WidgetSnapshot?] = []
    private var failsWrites = false

    func setFailsWrites(_ fails: Bool) { failsWrites = fails }

    func write(_ snapshot: WidgetSnapshot?) throws(StoreError) {
        guard !failsWrites else { throw .writeFailed }
        writes.append(snapshot)
    }
}
