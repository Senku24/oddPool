import Foundation

/// Turns what a swimmer typed into exact values, using their locale's separators.
///
/// Never goes through `Double` (app.md §05). Accepts up to two decimal places, the `⅓` preset
/// (`33⅓`), and grouping separators only in groups of three, so "17,5" in English is rejected
/// instead of read as 175.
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
        guard number.scale == 0, !number.hasThird else { throw .notWholeNumber }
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
        let hasThird = body.last == "⅓"
        if hasThird { body = body.dropLast() }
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
        return ParsedNumber(mantissa: mantissa, scale: fractionDigits.count, hasThird: hasThird)
    }

    /// Integer part: digits, optionally grouped in threes (first group 1–3 digits).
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

/// A non-negative number exactly as typed: `mantissa / 10^scale`, plus ⅓ when `hasThird`.
private struct ParsedNumber {
    let mantissa: Int64
    let scale: Int
    let hasThird: Bool

    func ticks(in unit: LengthUnit) throws(ValidationError) -> Int64 {
        if hasThird {
            // (n + ⅓) units = (3n + 1) × ticksPerUnit / 3; ticksPerUnit is divisible by 3.
            let thirds = try CheckedMath.add(CheckedMath.multiply(mantissa, 3), 1)
            return try CheckedMath.multiply(thirds, unit.ticksPerUnit / 3)
        }
        var divisor: Int64 = 1
        for _ in 0..<scale { divisor *= 10 }
        let scaled = try CheckedMath.multiply(mantissa, unit.ticksPerUnit)
        guard scaled % divisor == 0 else { throw .notExactInYards }
        return scaled / divisor
    }
}

extension Character {
    /// A decimal digit in any script (0–9, ٠–٩, …), not other numerals such as "⅓" or "Ⅳ".
    fileprivate var isDecimalDigit: Bool {
        unicodeScalars.count == 1 && unicodeScalars.first?.properties.numericType == .decimal
    }
}
