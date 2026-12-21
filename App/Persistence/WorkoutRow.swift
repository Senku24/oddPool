import Foundation
import OddPoolCore

/// One set as the swimmer wrote it, with an identity for reordering and an optional label.
struct WorkoutRow: Hashable, Identifiable, Sendable {
    let id: UUID
    /// Stroke or name, e.g. "Free". Never empty: blank text is stored as `nil`.
    let label: String?
    let set: SourceSet

    init(id: UUID = UUID(), label: String?, set: SourceSet) {
        self.id = id
        let trimmed = label?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.label = trimmed.isEmpty ? nil : trimmed
        self.set = set
    }
}

extension WorkoutRow: Codable {
    private enum CodingKeys: String, CodingKey { case id, label }

    /// The set's fields sit beside `id` and `label` (docs/data/schema.md).
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decode(UUID.self, forKey: .id),
            label: try container.decodeIfPresent(String.self, forKey: .label),
            set: try SourceSet(from: decoder))
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(label, forKey: .label)
        try set.encode(to: encoder)
    }
}

extension [WorkoutRow] {
    /// The unit all rows use, or `nil` for a mix or no rows. Totals then use the pool's unit.
    var sharedUnit: LengthUnit? {
        guard let first = first?.set.unit, allSatisfy({ $0.set.unit == first }) else { return nil }
        return first
    }
}
