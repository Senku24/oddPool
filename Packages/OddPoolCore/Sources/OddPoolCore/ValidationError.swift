/// Why an input or a calculation was rejected. Never clamped or rounded silently (agents.md §3).
///
/// The app maps each case to inline copy in one place.
public enum ValidationError: Error, Equatable, Hashable, Sendable {
    /// The field is blank.
    case empty
    /// The text is not a number in the user's locale (bad separator, stray characters).
    case notANumber
    /// The number starts with a minus sign.
    case negative
    /// A whole number was required (reps, rest, rows) but the text has a fraction.
    case notWholeNumber
    /// More digits after the decimal separator than allowed.
    case tooManyDecimals(maximum: Int)
    /// A yard value whose hundredths are not exact in ticks (ADR 0005).
    case notExactInYards
    /// The value is a number but outside the product bounds for this field (`InputLimits`).
    case outOfRange(InputField)
    /// A value or result is too large to represent exactly.
    case overflow
}
