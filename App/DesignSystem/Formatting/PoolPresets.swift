import OddPoolCore

/// Preset pools in the Pools sheet (design.md §8). 33⅓ m is a shortcut on the custom pool page.
enum PoolPresets {
    /// 20 m, 25 m, 50 m and 25 yd. Each literal is inside `InputLimits`; one that is not
    /// is left out rather than crashing, and `PoolPresetsTests` fails.
    static let all: [Pool] = [
        try? Pool(length: .whole(20, .metres), unit: .metres),
        try? Pool(length: .whole(25, .metres), unit: .metres),
        try? Pool(length: .whole(50, .metres), unit: .metres),
        try? Pool(length: .whole(25, .yards), unit: .yards),
    ].compactMap { $0 }
}
