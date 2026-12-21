/// An ordered list of sets swum one after another, 1–50 rows.
public struct Workout: Hashable, Codable, Sendable {
    /// The rows in swim order.
    public let rows: [SourceSet]

    /// - Throws: `ValidationError.outOfRange(.rows)` for 0 or more than 50 rows.
    public init(rows: [SourceSet]) throws(ValidationError) {
        guard InputLimits.rows.contains(rows.count) else { throw .outOfRange(.rows) }
        self.rows = rows
    }
}

extension Workout {
    private enum CodingKeys: String, CodingKey { case rows }

    /// Decodes through the validating initializer, so stored data cannot bypass `InputLimits`.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        try self.init(rows: container.decode([SourceSet].self, forKey: .rows))
    }
}
