import Foundation

/// The "Rep counts changed" confirmation shown before pinning or exporting (app.md §04).
enum RepChangeText {
    /// One line per changed set, then the rest that adds or removes.
    static func message(for changes: [RepChange], locale: Locale = .current) -> String {
        var lines = changes.map { change in
            let name = change.label ?? String(localized: "workout.row.setNumber \(change.position)")
            return String(localized: "workout.confirm.row \(name) \(change.from) \(change.to)")
        }
        let rest = changes.reduce(0) { $0 + $1.restSeconds }
        if rest > 0 { lines.append(String(localized: "workout.confirm.rest \(duration(rest, locale: locale))")) }
        if rest < 0 { lines.append(String(localized: "summary.restLess \(duration(rest, locale: locale))")) }
        return lines.joined(separator: "\n")
    }

    /// "In all, that adds 1 minute of rest.", or `nil` when total rest is the same.
    static func summary(of changes: [RepChange], locale: Locale) -> String? {
        let rest = changes.reduce(0) { $0 + $1.restSeconds }
        guard rest != 0 else { return nil }
        let duration = duration(rest, locale: locale)
        return rest > 0
            ? String(localized: "summary.rest \(duration)") : String(localized: "summary.restLess \(duration)")
    }

    private static func duration(_ seconds: Int, locale: Locale) -> String {
        Duration.seconds(abs(seconds))
            .formatted(.units(allowed: [.minutes, .seconds], width: .wide).locale(locale))
    }
}
