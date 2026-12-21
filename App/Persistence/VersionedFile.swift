/// A JSON document that states its schema version.
protocol VersionedFile: Codable, Sendable {
    static var currentSchemaVersion: Int { get }
    var schemaVersion: Int { get }
}
