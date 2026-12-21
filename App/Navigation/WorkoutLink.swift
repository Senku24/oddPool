import Foundation

/// `oddpool://deck/<uuid>` and `oddpool://summary/<uuid>`. Extension-safe: the Live Activity builds
/// these links and the app opens them.
enum WorkoutLink: Hashable, Sendable {
    case deck(UUID)
    case summary(UUID)

    private static let scheme = "oddpool"

    init?(_ url: URL) {
        let parts = url.pathComponents.filter { $0 != "/" }
        guard url.scheme?.lowercased() == Self.scheme, parts.count == 1, let id = UUID(uuidString: parts[0]) else {
            return nil
        }
        switch url.host()?.lowercased() {
        case "deck": self = .deck(id)
        case "summary": self = .summary(id)
        default: return nil
        }
    }

    var url: URL? {
        switch self {
        case .deck(let id): URL(string: "\(Self.scheme)://deck/\(id.uuidString)")
        case .summary(let id): URL(string: "\(Self.scheme)://summary/\(id.uuidString)")
        }
    }
}
