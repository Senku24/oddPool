import Foundation
import OddPoolCore

/// Distances as text with their unit, for display and for VoiceOver (strings.md §2).
///
/// Display uses short units joined by a no-break space ("40 m"), so a number and its unit never
/// split. VoiceOver uses long units ("40 metres", "1 metre"). Values come from the exact
/// `DistanceFormatter`; nothing is parsed back from these strings.
struct DistanceText: Sendable {
    let formatter: DistanceFormatter
    /// Decides digits and separators, here and in the formatter.
    let locale: Locale

    init(locale: Locale = .current) {
        self.locale = locale
        formatter = DistanceFormatter(locale: locale)
    }

    /// The bare number, e.g. "40", "33⅓", "≈ 3.28".
    func number(_ distance: Distance, in unit: LengthUnit, signed: Bool = false) -> String {
        formatter.format(distance, in: unit, signed: signed).text
    }

    /// Number and short unit, e.g. "40 m".
    func short(_ distance: Distance, in unit: LengthUnit, signed: Bool = false) -> String {
        number(distance, in: unit, signed: signed) + "\u{00A0}" + Self.shortUnit(unit)
    }

    /// Number and long unit for VoiceOver, e.g. "40 metres", "1 metre".
    func spoken(_ distance: Distance, in unit: LengthUnit) -> String {
        let text = number(distance, in: unit)
        let isOne = distance.ticks == unit.ticksPerUnit
        switch (unit, isOne) {
        case (.metres, true): return String(localized: "unit.metre.long.one \(text)")
        case (.metres, false): return String(localized: "unit.metre.long.other \(text)")
        case (.yards, true): return String(localized: "unit.yard.long.one \(text)")
        case (.yards, false): return String(localized: "unit.yard.long.other \(text)")
        }
    }

    /// "m" or "yd", localized.
    static func shortUnit(_ unit: LengthUnit) -> String {
        switch unit {
        case .metres: String(localized: "unit.metre.short")
        case .yards: String(localized: "unit.yard.short")
        }
    }
}
