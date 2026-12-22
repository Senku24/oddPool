import Foundation
import OddPoolCore

/// The values a number can be scrolled to: evenly spaced, exact integers (design.md §5 NumberField).
///
/// Counts and seconds are plain integers; distances are ticks. Typing can still give any value
/// between two steps, and the ruler then rests between them.
struct NumberScale: Equatable {
    enum Kind: Equatable {
        /// `minimumDigits` pads with zeros: 2 for seconds, "05".
        case whole(minimumDigits: Int)
        case distance(LengthUnit)
    }

    let kind: Kind
    /// The value of the first step.
    let first: Int64
    let step: Int64
    /// How many steps there are, at least 1.
    let count: Int
    /// Values that are a multiple of this carry a label.
    let labelInterval: Int64
    /// Where the ruler waits while the field is blank.
    let resting: Int64

    private init(kind: Kind, values: ClosedRange<Int64>, step: Int64, labelInterval: Int64, resting: Int64) {
        self.kind = kind
        first = values.lowerBound
        self.step = step
        count = Int(clamping: (values.upperBound - values.lowerBound) / step) + 1
        self.labelInterval = labelInterval
        self.resting = resting
    }

    var last: Int64 { value(at: count - 1) }

    /// The value of a step; `index` is 0-based.
    func value(at index: Int) -> Int64 { first + Int64(index) * step }

    /// Where a value sits, in steps from the first one. For drawing only.
    func position(of value: Int64) -> CGFloat { CGFloat(value - first) / CGFloat(step) }

    func hasLabel(at index: Int) -> Bool { value(at: index).isMultiple(of: labelInterval) }

    /// The next step up or down from a value, for VoiceOver. `nil` at the end of the scale.
    func value(after value: Int64?, isIncrease: Bool) -> Int64? {
        guard let value else { return resting }
        if value < first { return isIncrease ? first : nil }
        if value > last { return isIncrease ? nil : last }
        let (steps, remainder) = (value - first).quotientAndRemainder(dividingBy: step)
        let index = Int(clamping: isIncrease ? steps + 1 : (remainder == 0 ? steps - 1 : steps))
        return (0..<count).contains(index) ? self.value(at: index) : nil
    }

    // MARK: Text

    /// The text to put in the field for a value; reading it back gives the same value.
    func text(for value: Int64, locale: Locale) -> String {
        switch kind {
        case .whole(let minimumDigits):
            value.formatted(.number.precision(.integerLength(minimumDigits...)).locale(locale))
        case .distance(let unit):
            DistanceFormatter(locale: locale).format(Distance(ticks: value), in: unit).text
        }
    }

    /// The value typed in the field, or `nil` when it is blank or not a number.
    func value(of text: String, locale: Locale) -> Int64? {
        let parser = NumberInputParser(locale: locale)
        switch kind {
        case .whole: return (try? parser.wholeNumber(from: text)).map(Int64.init)
        case .distance(let unit): return try? parser.distance(from: text, unit: unit).ticks
        }
    }

    func spoken(_ value: Int64, locale: Locale) -> String {
        switch kind {
        case .whole: value.formatted(.number.locale(locale))
        case .distance(let unit): DistanceText(locale: locale).spoken(Distance(ticks: value), in: unit)
        }
    }
}

// MARK: Scales

extension NumberScale {
    /// 1–200, one at a time.
    static let reps = whole(InputLimits.reps, step: 1, labelInterval: 5)
    /// 0–600 seconds in steps of 5.
    static let restSeconds = whole(InputLimits.restSeconds, step: 5, labelInterval: 15)
    /// 0–999 minutes.
    static let minutes = whole(0...999, step: 1, labelInterval: 5)
    /// 0–59 seconds, always two digits.
    static let seconds = whole(0...59, step: 1, labelInterval: 5, minimumDigits: 2)

    /// 25 to 10,000 in steps of 25: the distances swimming sets are written in.
    static func swimDistance(_ unit: LengthUnit) -> NumberScale {
        distance(unit, limits: InputLimits.distancePerRepTicks, units: 25, labelUnits: 100, restingUnits: 100)
    }

    /// Every whole metre or yard a pool can be.
    static func poolLength(_ unit: LengthUnit) -> NumberScale {
        distance(unit, limits: InputLimits.poolLengthTicks, units: 1, labelUnits: 5, restingUnits: 25)
    }

    private static func whole(
        _ values: ClosedRange<Int>, step: Int64, labelInterval: Int64, minimumDigits: Int = 1
    ) -> NumberScale {
        let first = Int64(values.lowerBound)
        return NumberScale(
            kind: .whole(minimumDigits: minimumDigits), values: first...Int64(values.upperBound), step: step,
            labelInterval: labelInterval, resting: first)
    }

    /// Whole multiples of `units` inside `limits`, which are in ticks.
    private static func distance(
        _ unit: LengthUnit, limits: ClosedRange<Int64>, units: Int64, labelUnits: Int64, restingUnits: Int64
    ) -> NumberScale {
        let step = units * unit.ticksPerUnit
        let first = (limits.lowerBound + step - 1) / step * step
        let last = limits.upperBound / step * step
        return NumberScale(
            kind: .distance(unit), values: first...last, step: step, labelInterval: labelUnits * unit.ticksPerUnit,
            resting: restingUnits * unit.ticksPerUnit)
    }
}
