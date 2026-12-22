import Foundation
import OddPoolCore

/// What was typed on Pace, and the pace it gives (app.md §04, plan.md §7.6). Never stored, and never
/// touches a plan.
struct PaceDraft: Equatable {
    enum Field: Hashable {
        case distance, minutes, seconds
    }

    enum Outcome: Equatable {
        /// Something is still blank.
        case incomplete
        case invalid(Field, message: String)
        /// The pace for 100 m or 100 yd, and for one length of the pool.
        case pace(perHundred: PaceResult, perLength: PaceResult)
    }

    var distanceText = ""
    var unit: LengthUnit
    var minutesText = ""
    var secondsText = ""

    private static let minutes = 0...999
    private static let seconds = 0...59
    /// "0" may still become "05"; two digits are a finished answer.
    private static let secondsDigits = 2

    /// The pace is only shown when everything typed is valid. Nothing is corrected or clamped.
    func outcome(pool: Pool, locale: Locale) -> Outcome {
        let parser = NumberInputParser(locale: locale)
        var distance: Distance?
        if !isBlank(distanceText) {
            switch parsedDistance(parser) {
            case .success(let value): distance = value
            case .failure(let error): return .invalid(.distance, message: message(for: error))
            }
        }
        guard let minutes = whole(minutesText, in: Self.minutes, parser) else {
            return .invalid(.minutes, message: String(localized: "error.minutes"))
        }
        guard let seconds = whole(secondsText, in: Self.seconds, parser) else {
            return .invalid(.seconds, message: String(localized: "error.seconds"))
        }
        let total = minutes * 60 + seconds
        if total == 0 {
            guard secondsText.count >= Self.secondsDigits else { return .incomplete }
            return .invalid(.seconds, message: String(localized: "error.time.zero"))
        }
        guard let distance else { return .incomplete }
        do {
            return .pace(
                perHundred: try PaceCalculator.pace(
                    seconds: total, distance: distance, per: .whole(100, unit)),
                perLength: try PaceCalculator.pace(seconds: total, distance: distance, per: pool.length))
        } catch {
            // Valid numbers that still round to no time at all, such as 100 m in 0:01.
            return .invalid(.seconds, message: String(localized: "error.time.short"))
        }
    }

    private func parsedDistance(_ parser: NumberInputParser) -> Result<Distance, ValidationError> {
        do {
            let distance = try parser.distance(from: distanceText, unit: unit)
            guard InputLimits.distancePerRepTicks.contains(distance.ticks) else {
                return .failure(.outOfRange(.paceDistance))
            }
            return .success(distance)
        } catch {
            return .failure(error)
        }
    }

    /// Blank counts as zero: "8" minutes alone is 8:00. `nil` when it is not a whole number in range.
    private func whole(_ text: String, in range: ClosedRange<Int>, _ parser: NumberInputParser) -> Int? {
        if isBlank(text) { return 0 }
        guard let value = try? parser.wholeNumber(from: text), range.contains(value) else { return nil }
        return value
    }

    private func isBlank(_ text: String) -> Bool { text.allSatisfy(\.isWhitespace) }

    private func message(for error: ValidationError) -> String {
        switch error {
        case .notANumber, .tooManyDecimals: String(localized: "error.number")
        case .notExactInYards: String(localized: "error.yardsExact")
        default: unit == .yards ? String(localized: "error.distance.yards") : String(localized: "error.distance")
        }
    }
}
