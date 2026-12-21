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
        let duration = Duration.seconds(abs(rest))
            .formatted(.units(allowed: [.minutes, .seconds], width: .wide).locale(locale))
        if rest > 0 { lines.append(String(localized: "workout.confirm.rest \(duration)")) }
        if rest < 0 { lines.append(String(localized: "summary.restLess \(duration)")) }
        return lines.joined(separator: "\n")
    }
}
