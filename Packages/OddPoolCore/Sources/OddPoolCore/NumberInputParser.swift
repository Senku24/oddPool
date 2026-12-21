import Foundation

/// Turns what a swimmer typed into exact values, using their locale's separators.
///
/// Never goes through `Double` (app.md §05). Accepts up to two decimal places, whole numbers
/// followed by "⅓" or "⅔" (the 33⅓ preset, and the 66⅔ the formatter can show), and grouping
/// separators only in groups of three, so "17,5" in English is rejected instead of read as 175.
public struct NumberInputParser: Sendable {
    /// Most digits accepted after the decimal separator.
    public static let maximumFractionDigits = 2

    private let decimalSeparator: Character
    private let groupingSeparators: Set<Character>

    /// - Parameter locale: the user's locale; decides the decimal and grouping separators.
    public init(locale: Locale) {
        decimalSeparator = locale.decimalSeparator?.first ?? "."
        let grouping = locale.groupingSeparator?.first ?? ","
        // Space-like grouping (fr: U+202F) also accepts the spaces people actually type.
        groupingSeparators = grouping.isWhitespace ? [" ", "\u{00A0}", "\u{202F}"] : [grouping]
    }

    /// Parses a distance such as "17.5", "1,000" or "33⅓" in `unit`.
    /// - Throws: `ValidationError` (`.empty`, `.negative`, `.notANumber`, `.tooManyDecimals`,
    ///   `.notExactInYards`, `.overflow`). Bounds are checked by `Pool` and `SourceSet`.
    public func distance(from text: String, unit: LengthUnit) throws(ValidationError) -> Distance {
        let number = try parse(text)
        return Distance(ticks: try number.ticks(in: unit))
    }

    /// Parses a whole number such as reps or rest seconds ("8", "1,000").
    /// - Throws: `ValidationError` (`.empty`, `.negative`, `.notANumber`, `.notWholeNumber`, `.overflow`).
    public func wholeNumber(from text: String) throws(ValidationError) -> Int {
        let number = try parse(text)
        guard number.scale == 0, number.thirds == 0 else { throw .notWholeNumber }
        guard let value = Int(exactly: number.mantissa) else { throw .overflow }
        return value
    }

    private func parse(_ text: String) throws(ValidationError) -> ParsedNumber {
        var body = Substring(text.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !body.isEmpty else { throw .empty }
        if let first = body.first, first == "-" || first == "\u{2212}" {
            guard body.count > 1 else { throw .notANumber }
            throw .negative
        }
        var thirds = 0
        if let last = body.last, let value = Self.thirdsValue[last] {
            thirds = value
            body = body.dropLast()
            while body.last?.isWhitespace == true { body = body.dropLast() }
        }
        let hasThird = thirds > 0
        let parts = body.split(separator: decimalSeparator, omittingEmptySubsequences: false)
        guard parts.count <= 2 else { throw .notANumber }
        let integerDigits = try groupedDigits(parts[0])
        let fractionDigits = parts.count == 2 ? Array(parts[1]) : []
        if parts.count == 2 {
            guard !fractionDigits.isEmpty, !hasThird else { throw .notANumber }
            guard fractionDigits.allSatisfy(\.isDecimalDigit) else { throw .notANumber }
            guard fractionDigits.count <= Self.maximumFractionDigits else {
                throw .tooManyDecimals(maximum: Self.maximumFractionDigits)
            }
        }
        let mantissa = try Self.accumulate(integerDigits + fractionDigits)
        return ParsedNumber(mantissa: mantissa, scale: fractionDigits.count, thirds: thirds)
    }

    /// Integer part: digits, optionally grouped in threes (first group 1–3 digits).
    /// The vulgar fractions accepted after a whole number, in thirds.
    private static let thirdsValue: [Character: Int] = ["⅓": 1, "⅔": 2]

    private func groupedDigits(_ text: Substring) throws(ValidationError) -> [Character] {
        guard !text.isEmpty else { throw .notANumber }
        let groups = text.split(omittingEmptySubsequences: false) { groupingSeparators.contains($0) }
        for (index, group) in groups.enumerated() {
            guard !group.isEmpty, group.allSatisfy(\.isDecimalDigit) else { throw .notANumber }
            if groups.count > 1 {
                let valid = index == 0 ? (1...3).contains(group.count) : group.count == 3
                guard valid else { throw .notANumber }
            }
        }
        return groups.flatMap { Array($0) }
    }

    private static func accumulate(_ digits: [Character]) throws(ValidationError) -> Int64 {
        var value: Int64 = 0
        for digit in digits {
            guard let digitValue = digit.wholeNumberValue else { throw .notANumber }
            value = try CheckedMath.add(CheckedMath.multiply(value, 10), Int64(digitValue))
        }
        return value
    }
}
