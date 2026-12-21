import Foundation

/// "Today", "Yesterday", "Fri" within the last week, else "12 Dec".
enum SavedDate {
    static func text(
        for date: Date, now: Date = .now, locale: Locale = .current, calendar: Calendar = .current
    ) -> String {
        let days =
            calendar.dateComponents(
                [.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)
            ).day ?? 0
        switch days {
        case 0: return String(localized: "saved.today")
        case 1: return String(localized: "saved.yesterday")
        case 2...6: return date.formatted(style(locale, calendar).weekday(.abbreviated))
        default: return date.formatted(style(locale, calendar).day().month(.abbreviated))
        }
    }

    private static func style(_ locale: Locale, _ calendar: Calendar) -> Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
    }
}
