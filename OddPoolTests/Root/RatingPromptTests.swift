import Foundation
import Testing

@testable import OddPool

/// When Apple's rating window may be asked for (ADR 0012).
@MainActor
@Suite("Rating prompt")
struct RatingPromptTests {
    private let defaults = HintFixtures.defaults()

    private func prompt(version: String = "1.0.1") throws -> RatingPrompt {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        return RatingPrompt(defaults: defaults, version: version, calendar: calendar)
    }

    private func date(_ text: String) throws -> Date { try Date(text, strategy: .iso8601) }

    @Test("Due only after finishing a workout on a later day than the first")
    func laterDay() throws {
        let prompt = try prompt()
        #expect(!prompt.isDue)
        prompt.workoutFinished(at: try date("2027-01-14T18:00:00Z"))
        prompt.workoutFinished(at: try date("2027-01-14T23:59:00Z"))
        #expect(!prompt.isDue)
        // A new day alone is not enough: a summary may have been left open overnight.
        let relaunched = try self.prompt()
        #expect(!relaunched.isDue)
        relaunched.workoutFinished(at: try date("2027-01-15T00:01:00Z"))
        #expect(relaunched.isDue)
    }

    @Test("Asked once per version, also after a relaunch")
    func oncePerVersion() throws {
        let later = try date("2027-01-16T18:00:00Z")
        let first = try prompt()
        first.workoutFinished(at: try date("2027-01-14T18:00:00Z"))
        first.workoutFinished(at: later)
        first.asked()
        #expect(!first.isDue)
        for (version, isDue) in [("1.0.1", false), ("1.1", true)] {
            let relaunched = try prompt(version: version)
            relaunched.workoutFinished(at: later)
            #expect(relaunched.isDue == isDue)
        }
    }

    @Test("Erase all data forgets both")
    func erase() throws {
        let prompt = try prompt()
        prompt.workoutFinished(at: try date("2027-01-14T18:00:00Z"))
        prompt.asked()
        prompt.erase()
        #expect(defaults.object(forKey: RatingPrompt.firstFinishKey) == nil)
        #expect(defaults.object(forKey: RatingPrompt.askedVersionKey) == nil)
        #expect(!prompt.isDue)
    }
}
