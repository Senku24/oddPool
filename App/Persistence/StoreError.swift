/// Why a file could not be read or written.
enum StoreError: Error, Equatable {
    /// Written by a newer app version, or no migration exists.
    case unsupportedVersion(Int)
    /// The file exists but could not be read or set aside, so writing would lose it.
    case blockedByUnreadableFile
    case writeFailed
}
