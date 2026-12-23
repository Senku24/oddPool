import SwiftUI

/// The four first-time steps, in the order the app is used.
enum WalkthroughStep: Int, CaseIterable, Identifiable {
    case sets, pool, keep, start

    var id: Int { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .sets: "walkthrough.sets.title"
        case .pool: "walkthrough.pool.title"
        case .keep: "walkthrough.keep.title"
        case .start: "walkthrough.start.title"
        }
    }

    var message: LocalizedStringKey {
        switch self {
        case .sets: "walkthrough.sets.body"
        case .pool: "walkthrough.pool.body"
        case .keep: "walkthrough.keep.body"
        case .start: "walkthrough.start.body"
        }
    }

    var next: WalkthroughStep? { WalkthroughStep(rawValue: rawValue + 1) }
    var previous: WalkthroughStep? { WalkthroughStep(rawValue: rawValue - 1) }
}
