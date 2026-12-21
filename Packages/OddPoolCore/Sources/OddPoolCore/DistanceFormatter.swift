import Foundation

/// Ticks → localized text, one way only. Never parse this output back for math (app.md §05).
///
/// Shows up to two decimals, thirds as "⅓"/"⅔", and anything else rounded with "≈".
public struct DistanceFormatter: Sendable {
    /// Marks a rounded value; the non-breaking space keeps it with its number.
    public static let approximatePrefix = "≈\u{00A0}"
    /// The true minus sign, used for negative values.
    public static let minusSign = "\u{2212}"

    private let locale: Locale

    /// - Parameter locale: decides digits, decimal and grouping separators.
    public init(locale: Locale) {
        self.locale = locale
    }

    /// Formats `distance` in `unit`.
    /// - Parameter signed: show "+" on positive values, as for a delta. Negative values always
    ///   show "−"; zero shows no sign.
    public func format(_ distance: Distance, in unit: LengthUnit, signed: Bool = false) -> FormattedDistance {
        let perUnit = unit.ticksPerUnit
        let magnitude = distance.magnitude.ticks
        let whole = magnitude / perUnit
        let remainder = magnitude % perUnit
        let sign = distance.ticks < 0 ? Self.minusSign : (signed && distance.ticks > 0 ? "+" : "")
        if (remainder * 100) % perUnit == 0 {
            return FormattedDistance(
                text: sign + decimal(whole * 100 + remainder * 100 / perUnit), isApproximate: false)
        }
        if (remainder * 3) % perUnit == 0 {
            let fraction = remainder * 3 / perUnit == 1 ? "⅓" : "⅔"
            return FormattedDistance(text: sign + decimal(whole * 100) + fraction, isApproximate: false)
        }
        // Half up to the nearest hundredth; may carry into the whole part.
        let hundredths = whole * 100 + (remainder * 200 + perUnit) / (2 * perUnit)
        return FormattedDistance(text: Self.approximatePrefix + sign + decimal(hundredths), isApproximate: true)
    }

    /// Locale text for `hundredths / 100`, with no trailing zeros.
    private func decimal(_ hundredths: Int64) -> String {
        let value = Decimal(sign: .plus, exponent: -2, significand: Decimal(hundredths))
        return value.formatted(.number.locale(locale).precision(.fractionLength(0...2)))
    }
}
