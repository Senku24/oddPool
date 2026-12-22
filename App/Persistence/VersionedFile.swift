/// A JSON document that states its schema version.
protocol VersionedFile: Codable, Sendable {
    static var currentSchemaVersion: Int { get }
    /// The step from each older version of this file to the next (docs/data/schema.md).
    static var migrations: [Int: SchemaMigrator.Step] { get }
    var schemaVersion: Int { get }
}

extension VersionedFile {
    static var migrations: [Int: SchemaMigrator.Step] { [:] }
}
