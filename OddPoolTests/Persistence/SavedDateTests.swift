import Foundation
import Testing

@testable import OddPool

@Suite("Saved date")
struct SavedDateTests {
    @Test(
        "Recent days read as words, older ones as a date",
        arguments: [
            (0, "Today"), (1, "Yesterday"), (3, "Sat"), (10, "12 Dec"),
        ])
    func text(daysAgo: Int, expected: String) throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 1)))
        let date = try #require(calendar.date(byAdding: .day, value: -daysAgo, to: now))
        #expect(
            SavedDate.text(for: date, now: now, locale: Locale(identifier: "en_GB"), calendar: calendar) == expected)
    }
}
