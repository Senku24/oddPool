import Foundation
import Observation

/// Remembers which hints were seen and whether hints are on (onboarding-plan.md §5).
///
/// Kept in `UserDefaults`, apart from the library: hints are not the swimmer's data. When a hint is
/// due is decided in `AppModel+Hints`.
@MainActor
@Observable
final class HintCoordinator {
    static let enabledKey = "oddpool.hints.enabled"
    static let seenKey = "oddpool.hints.seen"

    /// Settings › Show hints.
    private(set) var isEnabled: Bool
    /// Stored identifiers, including any a newer app version wrote. `nil` until `start`.
    private var seen: [String]?
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
        isEnabled = defaults.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    /// Call once the files were read. A phone that has data but no record was restored from a backup,
    /// so its owner already knows the app: every hint then counts as seen.
    func start(hasExistingData: Bool) {
        if let stored = defaults.stringArray(forKey: Self.seenKey) {
            seen = stored
        } else {
            store(hasExistingData ? Hint.allCases.map(\.rawValue) : [])
        }
    }

    /// True while the hint may still be shown.
    func isAvailable(_ hint: Hint) -> Bool {
        guard isEnabled, let seen else { return false }
        return !seen.contains(hint.rawValue)
    }

    func markSeen(_ hint: Hint) {
        guard let seen, !seen.contains(hint.rawValue) else { return }
        store(seen + [hint.rawValue])
    }

    /// Whether "Show hints again" would change anything.
    var hasSeenAny: Bool { seen?.isEmpty == false }

    func setEnabled(_ isOn: Bool) {
        isEnabled = isOn
        defaults.set(isOn, forKey: Self.enabledKey)
    }

    /// Settings › Show hints again.
    func replay() { store([]) }

    /// Erase all data: back to a first launch.
    func erase() {
        defaults.removeObject(forKey: Self.enabledKey)
        defaults.removeObject(forKey: Self.seenKey)
        isEnabled = true
        start(hasExistingData: false)
    }

    private func store(_ identifiers: [String]) {
        seen = identifiers
        defaults.set(identifiers, forKey: Self.seenKey)
    }
}
