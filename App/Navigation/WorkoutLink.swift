import Foundation

/// The app's links. Extension-safe: the widgets and the Live Activity build them, the app opens them.
enum WorkoutLink: Hashable, Sendable {
    /// `oddpool://deck/<uuid>`: swim the plan.
    case deck(UUID)
    /// `oddpool://summary/<uuid>`: the plan's totals, before swimming it.
    case summary(UUID)
    /// `oddpool://done/<uuid>`: the summary after the last set, from the Live Activity.
    case done(UUID)
    /// `oddpool://saved`: the Saved tab.
    case saved

    private static let scheme = "oddpool"

    init?(_ url: URL) {
        let parts = url.pathComponents.filter { $0 != "/" }
        guard url.scheme?.lowercased() == Self.scheme else { return nil }
        let host = url.host()?.lowercased()
        if host == "saved", parts.isEmpty {
            self = .saved
            return
        }
        guard parts.count == 1, let id = UUID(uuidString: parts[0]) else { return nil }
        switch host {
        case "deck": self = .deck(id)
        case "summary": self = .summary(id)
        case "done": self = .done(id)
        default: return nil
        }
    }

    var url: URL? {
        switch self {
        case .deck(let id): URL(string: "\(Self.scheme)://deck/\(id.uuidString)")
        case .summary(let id): URL(string: "\(Self.scheme)://summary/\(id.uuidString)")
        case .done(let id): URL(string: "\(Self.scheme)://done/\(id.uuidString)")
        case .saved: URL(string: "\(Self.scheme)://saved")
        }
    }
}
