import Foundation

@testable import OddPool

enum HintFixtures {
    /// Empty defaults that no other test and no app run uses.
    static func defaults() -> UserDefaults {
        let name = "HintTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name) ?? .standard
        defaults.removePersistentDomain(forName: name)
        return defaults
    }
}
