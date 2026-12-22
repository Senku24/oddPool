import Foundation

@testable import OddPool

/// An in-memory store whose writes can be made to fail.
actor FakeStore: PlanStoring {
    private(set) var library: Library?
    private(set) var draft: ConvertDraft?
    private(set) var deckPositions: DeckPositions
    private(set) var failsWrites = false
    private let loadedDraft: DraftLoad
    private var unopenedFile: URL?

    init(library: Library? = nil, draft: DraftLoad = .none, deckPositions: DeckPositions = DeckPositions()) {
        self.library = library
        self.deckPositions = deckPositions
        loadedDraft = draft
    }

    func setFailsWrites(_ fails: Bool) { failsWrites = fails }

    func setUnopenedFile(_ file: URL?) { unopenedFile = file }

    func loadLibrary() -> LibraryLoad { LibraryLoad(library: library ?? Library(), unopenedFile: unopenedFile) }

    func saveLibrary(_ library: Library) throws(StoreError) {
        guard !failsWrites else { throw .writeFailed }
        self.library = library
    }

    func retryRecovery() -> LibraryLoad { loadLibrary() }

    func loadDraft() -> DraftLoad { loadedDraft }

    func saveDraft(_ draft: ConvertDraft) throws(StoreError) {
        guard !failsWrites else { throw .writeFailed }
        self.draft = draft
    }

    func loadDeckPositions() -> DeckPositions { deckPositions }

    func saveDeckPositions(_ positions: DeckPositions) throws(StoreError) {
        guard !failsWrites else { throw .writeFailed }
        deckPositions = positions
    }

    func eraseAll() throws(StoreError) {
        guard !failsWrites else { throw .writeFailed }
        (library, draft, deckPositions, unopenedFile) = (nil, nil, DeckPositions(), nil)
    }
}
