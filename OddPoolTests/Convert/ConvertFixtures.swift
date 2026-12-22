import Foundation
import OddPoolCore

@testable import OddPool

/// Shared inputs for Convert tests, built from app.md §03 and §05.
enum ConvertFixtures {
    static func pool(_ metres: Int64) throws -> Pool {
        try Pool(length: .whole(metres, .metres), unit: .metres)
    }

    /// 25 yd.
    static func yardPool() throws -> Pool {
        try Pool(length: .whole(25, .yards), unit: .yards)
    }

    static func set(reps: Int, metres: Int64, rest: Int = 15) throws -> SourceSet {
        try SourceSet(reps: reps, distancePerRep: .whole(metres, .metres), unit: .metres, restSeconds: rest)
    }

    static let english = DistanceText(locale: Locale(identifier: "en_GB"))
}
