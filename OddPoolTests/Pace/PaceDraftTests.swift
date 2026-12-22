import Foundation
import OddPoolCore
import Testing

@testable import OddPool

/// What the Pace fields accept and the pace they give (app.md §04, plan.md §7.6).
@Suite("Pace draft")
struct PaceDraftTests {
    private let english = Locale(identifier: "en_GB")

    private func outcome(
        _ distance: String, _ minutes: String, _ seconds: String, unit: LengthUnit = .metres, pool: Pool? = nil,
        locale: Locale? = nil
    ) throws -> PaceDraft.Outcome {
        let draft = PaceDraft(distanceText: distance, unit: unit, minutesText: minutes, secondsText: seconds)
        return draft.outcome(pool: try pool ?? SampleWorkout.pool(), locale: locale ?? english)
    }

    private func texts(_ outcome: PaceDraft.Outcome) throws -> [String] {
        guard case .pace(let perHundred, let perLength) = outcome else {
            Issue.record("Expected a pace, got \(outcome)")
            return []
        }
        let text = PaceText(locale: english)
        return [text.short(perHundred), text.short(perLength)]
    }

    @Test("400 m in 8:00 is 2:00 per 100 m and 0:24 per 20 m length")
    func metres() throws {
        #expect(try texts(outcome("400", "8", "00")) == ["2:00", "0:24"])
        #expect(try texts(outcome("400", "8", "")) == ["2:00", "0:24"])
    }

    @Test("Yards quote per 100 yd; the pool keeps its own unit")
    func yards() throws {
        let pool = try Pool(length: .whole(25, .yards), unit: .yards)
        #expect(try texts(outcome("500", "7", "30", unit: .yards, pool: pool)) == ["1:30", "0:23"])
        #expect(try texts(outcome("400", "8", "0", locale: Locale(identifier: "de_DE"))) == ["2:00", "0:24"])
    }

    @Test(
        "Blank fields wait; they are not errors",
        arguments: [("", "", ""), ("400", "", ""), ("", "8", "00"), ("400", "0", "0")])
    func incomplete(distance: String, minutes: String, seconds: String) throws {
        #expect(try outcome(distance, minutes, seconds) == .incomplete)
    }

    @Test("Wrong values say what is wrong and are never corrected")
    func invalid() throws {
        #expect(
            try outcome("400", "8", "75")
                == .invalid(.seconds, message: "Seconds run from 0 to 59."))
        #expect(
            try outcome("400", "0", "00")
                == .invalid(.seconds, message: "Enter a time longer than 0:00."))
        #expect(
            try outcome("0", "8", "00")
                == .invalid(.distance, message: "Enter a distance from 1 m to 10,000 m."))
        #expect(
            try outcome("20000", "", "", unit: .yards)
                == .invalid(.distance, message: "Enter a distance from 1 yd to 10,936 yd."))
        #expect(try outcome("4oo", "", "") == .invalid(.distance, message: "Use digits, like 40 or 33.3."))
        #expect(try outcome("400", "1000", "") == .invalid(.minutes, message: "Minutes run from 0 to 999."))
        #expect(
            try outcome("10000", "", "02")
                == .invalid(.seconds, message: "That time is too short for this distance."))
    }

    @Test("Long paces keep counting minutes; VoiceOver hears words")
    func text() throws {
        let pace = try PaceCalculator.pace(seconds: 3_700, distance: .whole(100, .metres), per: .whole(100, .metres))
        #expect(PaceText(locale: english).short(pace) == "61:40")
        #expect(PaceText(locale: english).spoken(pace) == "61 minutes, 40 seconds")
    }
}
