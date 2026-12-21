import Foundation
import OddPoolCore

/// Hands the pinned plan to the widget. Injected so tests can fail writes.
protocol WidgetSnapshotWriting: Sendable {
    /// Replaces the snapshot, or removes it for `nil`, and has the widget redraw if it changed.
    func write(_ snapshot: WidgetSnapshot?) async throws(StoreError)
}

/// The only writer of `widget-snapshot.json`.
///
/// The file only repeats what the library holds, so a damaged one is replaced, not set aside.
actor WidgetSnapshotWriter: WidgetSnapshotWriting {
    private let file: URL?
    private let reload: @Sendable () -> Void

    init(file: URL?, reload: @escaping @Sendable () -> Void) {
        self.file = file
        self.reload = reload
    }

    func write(_ snapshot: WidgetSnapshot?) throws(StoreError) {
        guard let snapshot else { return try remove() }
        guard let file else { throw .writeFailed }
        if let current = WidgetSnapshotFile.read(file), current.hasSameContent(as: snapshot) { return }
        do {
            try snapshot.encoded().write(to: file, options: .atomic)
        } catch {
            throw .writeFailed
        }
        reload()
    }

    private func remove() throws(StoreError) {
        guard let file, FileManager.default.fileExists(atPath: file.path) else { return }
        do {
            try FileManager.default.removeItem(at: file)
        } catch {
            throw .writeFailed
        }
        reload()
    }
}
