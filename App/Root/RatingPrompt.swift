import Foundation

/// When to ask Apple for its rating window: once per app version, and only from the second day a
/// workout is finished, so it asks swimmers who came back (ADR 0012).
///
/// iOS decides whether the window shows, and never tells the app.
@MainActor
final class RatingPrompt {
    static let firstFinishKey = "oddpool.rating.firstFinish"
    static let askedVersionKey = "oddpool.rating.askedVersion"

    /// A workout was just finished and a rating may be asked for.
    private(set) var isDue = false

    private let defaults: UserDefaults
    private let version: String
    private let calendar: Calendar

    init(defaults: UserDefaults, version: String, calendar: Calendar = .autoupdatingCurrent) {
        self.defaults = defaults
        self.version = version
        self.calendar = calendar
    }

    /// Call when the last set is finished. Remembers the first time ever.
    func workoutFinished(at now: Date) {
        guard let firstFinish = defaults.object(forKey: Self.firstFinishKey) as? Date else {
            return defaults.set(now, forKey: Self.firstFinishKey)
        }
        isDue =
            defaults.string(forKey: Self.askedVersionKey) != version
            && calendar.startOfDay(for: firstFinish) < calendar.startOfDay(for: now)
    }

    func asked() {
        isDue = false
        defaults.set(version, forKey: Self.askedVersionKey)
    }

    /// Erase all data: back to a first launch.
    func erase() {
        isDue = false
        for key in [Self.firstFinishKey, Self.askedVersionKey] { defaults.removeObject(forKey: key) }
    }
}
