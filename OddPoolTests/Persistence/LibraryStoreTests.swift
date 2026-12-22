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

    @Test("Nothing on disk is an empty library, not a problem")
    func empty() async {
        #expect(await store().loadLibrary() == LibraryLoad(library: Library()))
        #expect(await store().loadDraft() == DraftLoad.none)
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

    @Test("Two damaged files in the same second are both kept")
    func corruptTwice() async throws {
        let store = store()
        try write("one", to: "library.json")
        _ = await store.loadLibrary()
        try write("two", to: "library.json")
        _ = await store.loadLibrary()
        #expect(try names() == ["library.corrupt-1700000000-2.json", "library.corrupt-1700000000.json"])
    }

    @Test("Try again merges a file that opens and keeps its bytes")
    func recovery() async throws {
        let old = try plan("Old")
        let new = try plan("New")
        let bytes = try JSONEncoder.store.encode(Library(plans: [old], pinnedPlanId: old.id))
        try write(String(decoding: bytes, as: UTF8.self), to: "library.corrupt-1.json")
        let store = store()
        try await store.saveLibrary(Library(plans: [new]))
        let load = await store.retryRecovery()
        #expect(load.unopenedFile == nil)
        #expect(load.library.plans == [new, old])
        #expect(load.library.pinnedPlanId == old.id)
        #expect(await self.store().loadLibrary() == load)
        #expect(try names() == ["library.json", "library.recovered-1.json"])
    }

    @Test("Try again on a file that still does not open changes nothing")
    func recoveryFails() async throws {
        try write("bad", to: "library.json")
        let store = store()
        let first = await store.loadLibrary()
        #expect(await store.retryRecovery() == first)
    }

    @Test("A file from a newer version is kept, not guessed at")
    func newerVersion() async throws {
        try write(#"{"schemaVersion": 99, "plans": [], "pools": []}"#, to: "library.json")
        #expect(await store().loadLibrary().unopenedFile != nil)
    }

    @Test("Results that do not match the rows are rejected")
    func tampered() async throws {
        let bytes = try JSONEncoder.store.encode(Library(plans: [plan("A")]))
        let text = String(decoding: bytes, as: UTF8.self)
            .replacingOccurrences(of: #""lengthsPerRep":2"#, with: #""lengthsPerRep":3"#)
        try write(text, to: "library.json")
        #expect(await store().loadLibrary().unopenedFile != nil)
    }

    @Test("A damaged draft is kept and reported")
    func corruptDraft() async throws {
        try write("bad", to: "draft.json")
        #expect(await store().loadDraft() == .unreadable)
        #expect(try names() == ["draft.corrupt-1700000000.json"])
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

    @Test("Deck positions survive a new launch; an unreadable file is kept and starts fresh")
    func deckPositions() async throws {
        let id = UUID()
        var positions = DeckPositions()
        positions.set(2, for: id)
        try await store().saveDeckPositions(positions)
        #expect(await store().loadDeckPositions() == positions)
        positions.set(0, for: id)
        #expect(positions == DeckPositions())
        try write("not json", to: "deck-position.json")
        #expect(await store().loadDeckPositions() == DeckPositions())
        #expect(try names() == ["deck-position.corrupt-1700000000.json"])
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

    @Test("Sets run wall to wall in order")
    func planSets() throws {
        let sets = try plan("Saturday").sets
        #expect(sets.map(\.reps) == [1, 10, 4, 5, 1] && sets.map(\.lengthsPerRep) == [10, 2, 5, 1, 5])
        #expect(sets.map(\.startWall) == [.start, .start, .start, .start, .far])
        #expect(sets.map(\.finishWall) == [.start, .start, .start, .far, .start])
        #expect(sets.map(\.lengthsBefore) == [0, 10, 30, 50, 55])
        #expect(sets.map(\.isChanged) == [false, true, false, true, false])
    }

    @Test("A version 1 draft opens unchanged as version 2, which added the workout's name")
    func draftVersion1() throws {
        let draft = try ConvertDraft.sample().loadingDemo()
        let current = String(decoding: try JSONEncoder.store.encode(draft), as: UTF8.self)
        let old = current.replacingOccurrences(of: #""schemaVersion":2"#, with: #""schemaVersion":1"#)
        #expect(old != current)
        #expect(try SchemaMigrator().decode(ConvertDraft.self, from: Data(old.utf8)) == draft)
    }

    @Test("A plan whose finish wall does not follow from its lengths is refused, never shown")
    func wrongWall() throws {
        let data = try JSONEncoder.store.encode(plan("Saturday"))
        let text = String(decoding: data, as: UTF8.self)
        for (wall, other) in [("start", "far"), ("far", "start")] {
            let range = try #require(text.range(of: "\"finishWall\":\"\(wall)\""))
            let wrong = text.replacingCharacters(in: range, with: "\"finishWall\":\"\(other)\"")
            #expect(throws: DecodingError.self) { try JSONDecoder.store.decode(SavedPlan.self, from: Data(wrong.utf8)) }
        }
    }
}
