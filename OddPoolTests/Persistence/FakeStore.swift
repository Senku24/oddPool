import Foundation

@testable import OddPool

/// An in-memory store whose writes can be made to fail.
actor FakeStore: PlanStoring {
    private(set) var library: Library?
    private(set) var draft: ConvertDraft?
    private(set) var failsWrites = false
    private let loadedDraft: DraftLoad

    init(library: Library? = nil, draft: DraftLoad = .none) {
        self.library = library
        loadedDraft = draft
    }

    func setFailsWrites(_ fails: Bool) { failsWrites = fails }

    func loadLibrary() -> LibraryLoad { LibraryLoad(library: library ?? Library()) }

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
}
