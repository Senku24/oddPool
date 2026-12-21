import Observation
import OddPoolCore

/// Keeps the widget's snapshot in step with the pinned plan, and remembers a write that failed.
@MainActor
@Observable
final class WidgetModel {
    private(set) var writeFailed = false

    private let writer: any WidgetSnapshotWriting
    private var latest: WidgetSnapshot?
    private var lastWrite: Task<Void, Never>?

    init(writer: any WidgetSnapshotWriting) { self.writer = writer }

    /// Shows a plan's totals, or the empty state for `nil`.
    func show(_ snapshot: WidgetSnapshot?) {
        latest = snapshot
        // One after another, always with the latest snapshot.
        lastWrite = Task { [previous = lastWrite] in
            await previous?.value
            do {
                try await writer.write(latest)
                writeFailed = false
            } catch {
                writeFailed = true
            }
        }
    }

    func retryWrite() async {
        guard writeFailed else { return }
        show(latest)
        await finishWriting()
    }

    func finishWriting() async { await lastWrite?.value }
}
