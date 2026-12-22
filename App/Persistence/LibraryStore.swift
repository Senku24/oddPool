import Foundation

/// The only reader and writer of `library.json`, `draft.json` and `deck-position.json` (plan.md §8).
///
/// Writes are atomic. A file that cannot be decoded is renamed `*.corrupt-<time>.json`, never
/// overwritten; one that cannot be read or renamed blocks writing until it can be.
actor LibraryStore: PlanStoring {
    private let directory: URL
    private let migrator: SchemaMigrator
    private let now: @Sendable () -> Date
    private var blockedFiles: Set<String> = []

    private static let libraryName = "library"
    private static let draftName = "draft"
    private static let deckName = "deck-position"

    init(
        directory: URL, migrator: SchemaMigrator = SchemaMigrator(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.directory = directory
        self.migrator = migrator
        self.now = now
    }

    /// Application Support/OddPool.
    static var defaultDirectory: URL { URL.applicationSupportDirectory.appending(path: "OddPool") }

    func loadLibrary() -> LibraryLoad {
        let library: Library
        switch load(Library.self, name: Self.libraryName) {
        case .value(let value): library = value
        case .missing, .setAside: library = Library()
        case .blocked: return LibraryLoad(library: Library(), unopenedFile: url(Self.libraryName))
        }
        return LibraryLoad(library: library, unopenedFile: setAsideFiles(Self.libraryName).last)
    }

    func saveLibrary(_ library: Library) throws(StoreError) {
        try write(library, name: Self.libraryName)
    }

    func retryRecovery() -> LibraryLoad {
        var current = loadLibrary()
        guard !blockedFiles.contains(Self.libraryName) else { return current }
        for file in setAsideFiles(Self.libraryName) {
            guard let data = try? Data(contentsOf: file),
                let recovered = try? migrator.decode(Library.self, from: data)
            else { continue }
            let merged = current.library.merging(recovered)
            do {
                try saveLibrary(merged)
                current.library = merged
                // Kept under another name, so the original bytes still exist after a merge.
                let kept = file.lastPathComponent.replacingOccurrences(of: ".corrupt-", with: ".recovered-")
                try FileManager.default.moveItem(at: file, to: directory.appending(path: kept))
            } catch { continue }
        }
        current.unopenedFile = setAsideFiles(Self.libraryName).last
        return current
    }

    func loadDraft() -> DraftLoad {
        switch load(ConvertDraft.self, name: Self.draftName) {
        case .value(let draft): .draft(draft)
        case .missing: .none
        case .setAside, .blocked: .unreadable
        }
    }

    func saveDraft(_ draft: ConvertDraft) throws(StoreError) {
        try write(draft, name: Self.draftName)
    }

    func loadDeckPositions() -> DeckPositions {
        guard case .value(let positions) = load(DeckPositions.self, name: Self.deckName) else { return DeckPositions() }
        return positions
    }

    func saveDeckPositions(_ positions: DeckPositions) throws(StoreError) {
        try write(positions, name: Self.deckName)
    }

    /// Also deletes the set-aside and recovered copies, which still hold the swimmer's data.
    func eraseAll() throws(StoreError) {
        let manager = FileManager.default
        guard manager.fileExists(atPath: directory.path) else { return }
        do {
            for file in try manager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            where Self.isOwn(file) {
                try manager.removeItem(at: file)
            }
        } catch {
            throw .writeFailed
        }
        blockedFiles = []
    }

    private static func isOwn(_ file: URL) -> Bool {
        [libraryName, draftName, deckName].contains { file.lastPathComponent.hasPrefix("\($0).") }
    }

    private enum Loaded<File> {
        case missing
        case value(File)
        case setAside, blocked
    }

    private func load<File: VersionedFile>(_ type: File.Type, name: String) -> Loaded<File> {
        let file = url(name)
        guard FileManager.default.fileExists(atPath: file.path) else {
            blockedFiles.remove(name)
            return .missing
        }
        guard let data = try? Data(contentsOf: file) else {
            blockedFiles.insert(name)
            return .blocked
        }
        if let value = try? migrator.decode(type, from: data) {
            blockedFiles.remove(name)
            return .value(value)
        }
        do {
            try FileManager.default.moveItem(at: file, to: setAsideURL(name))
            blockedFiles.remove(name)
            return .setAside
        } catch {
            blockedFiles.insert(name)
            return .blocked
        }
    }

    private func write(_ value: some Encodable, name: String) throws(StoreError) {
        guard !blockedFiles.contains(name) else { throw .blockedByUnreadableFile }
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try JSONEncoder.store.encode(value).write(to: url(name), options: .atomic)
        } catch {
            throw .writeFailed
        }
    }

    private func url(_ name: String) -> URL { directory.appending(path: "\(name).json") }

    /// A name no earlier file uses, so two failures in one second cannot collide.
    private func setAsideURL(_ name: String) -> URL {
        let stamp = Int(now().timeIntervalSince1970)
        let base = "\(name).corrupt-\(stamp)"
        var candidate = directory.appending(path: "\(base).json")
        var suffix = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = directory.appending(path: "\(base)-\(suffix).json")
            suffix += 1
        }
        return candidate
    }

    /// Oldest first.
    private func setAsideFiles(_ name: String) -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.lastPathComponent.hasPrefix("\(name).corrupt-") }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}
