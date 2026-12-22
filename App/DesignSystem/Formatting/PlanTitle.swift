import OddPoolCore

/// Default names for saved plans; the swimmer can rename any of them.
enum PlanTitle {
    /// "Sample workout", "Free · 8 × 50 m" or "5 sets · 1,200 m".
    static func suggested(rows: [WorkoutRow], pool: Pool, isSample: Bool, text: DistanceText) -> String {
        if isSample { return String(localized: "convert.sample.spoken") }
        if rows.count == 1, let row = rows.first {
            let figure = figure(row.set, text: text)
            return row.label.map { "\($0) · \(figure)" } ?? figure
        }
        let sets = String(localized: "unit.set \(rows.count)")
        let total = rows.reduce(Distance.zero) { sum, row in (try? sum.adding(row.set.totalDistance)) ?? sum }
        return "\(sets) · \(text.short(total, in: rows.sharedUnit ?? pool.unit))"
    }

    /// "8 × 50 m".
    static func figure(_ set: SourceSet, text: DistanceText) -> String {
        SetText.figure(reps: set.reps, distance: set.distancePerRep, unit: set.unit, text: text)
    }

    /// "Long Sunday (25 m)".
    static func copy(of title: String, pool: Pool, text: DistanceText) -> String {
        String(localized: "saved.copy.name \(title) \(text.short(pool.length, in: pool.unit))")
    }

    /// The title itself, or with the next free number when a saved plan already has it.
    static func unique(_ title: String, existing: [String]) -> String {
        existing.contains(title) ? duplicate(of: title, existing: existing) : title
    }

    /// "Long Sunday 2", or the next number not in use.
    static func duplicate(of title: String, existing: [String]) -> String {
        var number = 2
        while existing.contains("\(title) \(number)") { number += 1 }
        return "\(title) \(number)"
    }
}
