import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// plan.md §8.3: atomic writes, preserved bytes, recovery, migrations.
@Suite("Library store")
struct LibraryStoreTests {
    private let directory = URL.temporaryDirectory.appending(path: "OddPoolTests-\(UUID().uuidString)")
    private let now = Date(timeIntervalSince1970: 1_700_000_000)

    private func store() -> LibraryStore { LibraryStore(directory: directory, now: { [now] in now }) }

    private func plan(_ title: String) throws -> SavedPlan {
        try SavedPlan(
            title: title, pool: SampleWorkout.pool(), rows: SampleWorkout.demoRows(), strategy: .matchDistance,
            returnAfterEachRep: false, now: now)
    }

    private func write(_ text: String, to name: String) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(text.utf8).write(to: directory.appending(path: name))
    }

    private func names() throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: directory.path).sorted()
    }

    @Test("Library and draft survive a new launch")
    func roundTrip() async throws {
        let plan = try plan("Saturday")
        let pool = StoredPool(name: "Lido", pool: try SampleWorkout.pool(), createdAt: now)
        let library = Library(pools: [pool], plans: [plan], pinnedPlanId: plan.id)
        let draft = try ConvertDraft.sample()
        try await store().saveLibrary(library)
        try await store().saveDraft(draft)
        #expect(await store().loadLibrary() == LibraryLoad(library: library))
        #expect(await store().loadDraft() == .draft(draft))
    }

    @Test("A damaged library is kept byte for byte and new saves do not touch it")
    func corrupt() async throws {
        try write("{ not json", to: "library.json")
        let store = store()
        let load = await store.loadLibrary()
        #expect(load.library == Library())
        let kept = try #require(load.unopenedFile)
        try await store.saveLibrary(Library(plans: [plan("New")]))
        #expect(try Data(contentsOf: kept) == Data("{ not json".utf8))
        #expect(try names() == ["library.corrupt-1700000000.json", "library.json"])
        #expect(await store.loadLibrary().unopenedFile != nil)
    }

    @Test("A failed write is reported")
    func writeFails() async throws {
        try write("a file where the folder should be", to: "blocked")
        let store = LibraryStore(directory: directory.appending(path: "blocked"))
        await #expect(throws: StoreError.writeFailed) { try await store.saveLibrary(Library()) }
    }

    @Test("Migrations run in order up to the current version")
    func migration() throws {
        let migrator = SchemaMigrator(steps: [
            0: { _ in Data(#"{"schemaVersion": 1, "plans": [], "pools": []}"#.utf8) }
        ])
        let old = Data(#"{"schemaVersion": 0}"#.utf8)
        #expect(try migrator.decode(Library.self, from: old) == Library())
        #expect(throws: StoreError.unsupportedVersion(0)) { try SchemaMigrator().decode(Library.self, from: old) }
    }

    @Test("A row's JSON matches docs/data/schema.md")
    func rowFormat() throws {
        let id = try #require(UUID(uuidString: "00000000-0000-0000-0000-000000000001"))
        let row = WorkoutRow(id: id, label: " Free ", set: try SampleWorkout.set())
        let json = String(decoding: try JSONEncoder.store.encode(row), as: UTF8.self)
        #expect(
            json
                == #"{"distance":{"ticks":15000000},"id":"00000000-0000-0000-0000-000000000001","label":"Free","reps":8,"restSeconds":15,"unit":"m"}"#
        )
    }

    @Test("Erasing deletes every OddPool file, unreadable copies included, and nothing else")
    func eraseAll() async throws {
        let store = store()
        try await store.eraseAll()
        for name in [
            "library.json", "library.corrupt-1.json", "library.recovered-1.json", "draft.json", "draft.corrupt-1.json",
            "deck-position.json", "other.json",
        ] { try write("x", to: name) }
        try await store.eraseAll()
        #expect(try names() == ["other.json"])
        #expect(await store.loadLibrary() == LibraryLoad(library: Library()))
        try await store.saveLibrary(Library())
    }
}
