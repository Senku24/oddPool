import Foundation

/// Saved plans, pools and the draft on disk. Injected so tests can fail writes.
protocol PlanStoring: Sendable {
    func loadLibrary() async -> LibraryLoad
    func saveLibrary(_ library: Library) async throws(StoreError)
    /// Tries the set-aside files again and merges what opens into the current library.
    func retryRecovery() async -> LibraryLoad
    func loadDraft() async -> DraftLoad
    func saveDraft(_ draft: ConvertDraft) async throws(StoreError)
    /// Empty when there is no file or it could not be opened.
    func loadDeckPositions() async -> DeckPositions
    func saveDeckPositions(_ positions: DeckPositions) async throws(StoreError)
    /// Deletes every file, including ones that could not be opened.
    func eraseAll() async throws(StoreError)
}

/// The library plus the file to offer for sharing when an older one could not be opened.
struct LibraryLoad: Equatable, Sendable {
    var library: Library
    /// Non-nil while a library file on this phone cannot be opened.
    var unopenedFile: URL?
}

enum DraftLoad: Equatable, Sendable {
    case none
    case draft(ConvertDraft)
    /// The file could not be opened; its bytes were kept.
    case unreadable
}
