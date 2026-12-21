import Foundation
import OddPoolCore

/// A custom pool the swimmer added. The name stays on this phone.
struct StoredPool: Hashable, Codable, Identifiable, Sendable {
    let id: UUID
    let name: String?
    let pool: Pool
    let createdAt: Date

    init(id: UUID = UUID(), name: String?, pool: Pool, createdAt: Date) {
        self.id = id
        let trimmed = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.name = trimmed.isEmpty ? nil : trimmed
        self.pool = pool
        self.createdAt = createdAt
    }
}
