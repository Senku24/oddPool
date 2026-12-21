import Foundation
import OddPoolCore
import Testing
import os

@testable import OddPool

/// The file in the App Group.
@Suite("Widget snapshot writer")
struct WidgetSnapshotWriterTests {
    private let file = URL.temporaryDirectory.appending(path: "widget-\(UUID().uuidString).json")

    /// Reloads arrive from the writer's actor.
    private final class ReloadCounter: Sendable {
        private let total = OSAllocatedUnfairLock(initialState: 0)
        var count: Int { total.withLock { $0 } }
        func add() { total.withLock { $0 += 1 } }
    }

    private let plan: SavedPlan

    init() throws { plan = try DeckFixtures.plan() }

    private func snapshot(at time: TimeInterval = 0) -> WidgetSnapshot {
        WidgetSnapshot(plan: plan, text: ConvertFixtures.english, now: Date(timeIntervalSince1970: time))
    }

    @Test("Writes a file the widget can read, and reloads only when something changed")
    func writesOnce() async throws {
        let reloads = ReloadCounter()
        let writer = WidgetSnapshotWriter(file: file) { reloads.add() }
        try await writer.write(snapshot())
        #expect(WidgetSnapshotFile.read(file)?.totalLengths == 60)
        try await writer.write(snapshot(at: 99))
        #expect(reloads.count == 1)
        try await writer.write(nil)
        #expect(WidgetSnapshotFile.read(file) == nil && reloads.count == 2)
        try await writer.write(nil)
        #expect(reloads.count == 2)
    }

    @Test("Replaces a damaged file: it only repeats what the library holds")
    func damagedFile() async throws {
        try Data("oops".utf8).write(to: file)
        #expect(WidgetSnapshotFile.read(file) == nil)
        try await WidgetSnapshotWriter(file: file) {}.write(snapshot())
        #expect(WidgetSnapshotFile.read(file) != nil)
    }

    @Test("Without the App Group the write fails instead of pretending")
    func noContainer() async throws {
        let snapshot = self.snapshot()
        await #expect(throws: StoreError.writeFailed) { try await WidgetSnapshotWriter(file: nil) {}.write(snapshot) }
        try await WidgetSnapshotWriter(file: nil) {}.write(nil)
    }

    @Test("The app and the widget use the App Group from the entitlements")
    func appGroup() {
        #expect(WidgetSnapshotFile.url != nil)
    }
}
