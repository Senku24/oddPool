import Foundation
import OddPoolCore

/// The set editor's typed text. Validation keeps the text as typed and reports one message per field
/// (strings.md §13); a set is produced only when every field is valid.
struct SetDraft: Equatable {
    /// The outcome of `validate()`.
    struct Outcome: Equatable {
        let set: SourceSet?
        let errors: [InputField: String]
    }

    var label: String
    var repsText: String
    var distanceText: String
    var unit: LengthUnit
    var restText: String
    /// `nil` follows the workout's strategy.
    var strategyOverride: Strategy?
    private let locale: Locale

    init(row: WorkoutRow, locale: Locale) {
        let set = row.set
        self.locale = locale
        label = row.label ?? ""
        strategyOverride = set.strategyOverride
        repsText = set.reps.formatted(.number.locale(locale))
        distanceText = DistanceFormatter(locale: locale).format(set.distancePerRep, in: set.unit).text
        unit = set.unit
        restText = set.restSeconds.formatted(.number.locale(locale))
    }

    /// Blank reps, distance and rest for a new set in `unit`.
    init(newSetIn unit: LengthUnit, locale: Locale) {
        self.locale = locale
        self.unit = unit
        label = ""
        repsText = ""
        distanceText = ""
        restText = 0.formatted(.number.locale(locale))
    }

    func validate() -> Outcome {
        let parser = NumberInputParser(locale: locale)
        var errors: [InputField: String] = [:]
        // Each field is range-checked on its own, so every error shows at once.
        let reps = field(.reps, into: &errors) { () throws(ValidationError) in
            try Self.checked(parser.wholeNumber(from: repsText), in: InputLimits.reps, field: .reps)
        }
        let distance = field(.distancePerRep, into: &errors) { () throws(ValidationError) in
            let distance = try parser.distance(from: distanceText, unit: unit)
            _ = try Self.checked(distance.ticks, in: InputLimits.distancePerRepTicks, field: .distancePerRep)
            return distance
        }
        let rest = field(.rest, into: &errors) { () throws(ValidationError) in
            try Self.checked(parser.wholeNumber(from: restText), in: InputLimits.restSeconds, field: .rest)
        }
        guard let reps, let distance, let rest, errors.isEmpty else { return Outcome(set: nil, errors: errors) }
        do {
            let set = try SourceSet(
                reps: reps, distancePerRep: distance, unit: unit, restSeconds: rest, strategyOverride: strategyOverride)
            return Outcome(set: set, errors: [:])
        } catch {
            let field = Self.field(for: error)
            return Outcome(set: nil, errors: [field: message(for: error, field: field)])
        }
    }

    private func field<Value>(
        _ field: InputField, into errors: inout [InputField: String], parse: () throws(ValidationError) -> Value
    ) -> Value? {
        do {
            return try parse()
        } catch {
            errors[field] = message(for: error, field: field)
            return nil
        }
    }

    private static func checked<Value: Comparable>(
        _ value: Value, in range: ClosedRange<Value>, field: InputField
    ) throws(ValidationError) -> Value {
        guard range.contains(value) else { throw .outOfRange(field) }
        return value
    }

    private static func field(for error: ValidationError) -> InputField {
        if case .outOfRange(let field) = error { return field }
        return .distancePerRep
    }

    /// One line saying what is wrong and the allowed range, without blame (strings.md §1, §13).
    private func message(for error: ValidationError, field: InputField) -> String {
        switch error {
        case .notANumber, .tooManyDecimals:
            return String(localized: "error.number")
        case .notExactInYards:
            return String(localized: "error.yardsExact")
        default:
            switch field {
            case .reps: return String(localized: "error.reps")
            case .rest: return String(localized: "error.rest")
            default:
                return unit == .yards ? String(localized: "error.distance.yards") : String(localized: "error.distance")
            }
        }
    }
}
