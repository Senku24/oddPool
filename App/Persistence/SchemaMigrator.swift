import Foundation

/// Reads a versioned JSON document, applying migrations one version at a time.
struct SchemaMigrator: Sendable {
    /// Rewrites version `key` bytes as version `key + 1` bytes.
    typealias Step = @Sendable (Data) throws -> Data

    /// Empty at version 1. Add one step per bump, with a test (agents.md §8).
    var steps: [Int: Step] = [:]

    private struct Header: Decodable { let schemaVersion: Int }

    /// - Throws: `StoreError.unsupportedVersion` for a newer file or a missing step, or the decoding error.
    func decode<File: VersionedFile>(_ type: File.Type, from data: Data) throws -> File {
        var data = data
        var version = try JSONDecoder.store.decode(Header.self, from: data).schemaVersion
        while version != File.currentSchemaVersion {
            guard version < File.currentSchemaVersion, let step = steps[version] else {
                throw StoreError.unsupportedVersion(version)
            }
            data = try step(data)
            version += 1
        }
        return try JSONDecoder.store.decode(type, from: data)
    }
}

extension JSONDecoder {
    /// ISO-8601 dates, as documented in docs/data/schema.md.
    static var store: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}

extension JSONEncoder {
    static var store: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }
}
