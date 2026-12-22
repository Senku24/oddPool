import Foundation

/// Reads a versioned JSON document, applying migrations one version at a time.
struct SchemaMigrator: Sendable {
    /// Rewrites version `key` bytes as version `key + 1` bytes.
    typealias Step = @Sendable (Data) throws -> Data

    /// Steps that take the place of a file's own `migrations`, for tests.
    var steps: [Int: Step] = [:]

    private struct Header: Decodable { let schemaVersion: Int }

    /// - Throws: `StoreError.unsupportedVersion` for a newer file or a missing step, or the decoding error.
    func decode<File: VersionedFile>(_ type: File.Type, from data: Data) throws -> File {
        var data = data
        var version = try JSONDecoder.store.decode(Header.self, from: data).schemaVersion
        while version != File.currentSchemaVersion {
            guard version < File.currentSchemaVersion, let step = steps[version] ?? File.migrations[version] else {
                throw StoreError.unsupportedVersion(version)
            }
            data = try step(data)
            version += 1
        }
        return try JSONDecoder.store.decode(type, from: data)
    }

    /// A step for a version that only added optional fields: the same document with a new number.
    static func renumbered(to version: Int) -> Step {
        { data in
            guard var document = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw StoreError.unsupportedVersion(version - 1)
            }
            document["schemaVersion"] = version
            return try JSONSerialization.data(withJSONObject: document)
        }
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
