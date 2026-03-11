import Foundation

enum MatchCardDateFormatter {
    private static let defaultLocale = Locale(identifier: "pt_BR")

    private static let cachedTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = defaultLocale
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private static let cachedWeekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = defaultLocale
        formatter.dateFormat = "EEE"
        return formatter
    }()

    private static let cachedFullFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = defaultLocale
        formatter.dateFormat = "dd.MM HH:mm"
        return formatter
    }()

    static func makeBadgeText(
        for date: Date,
        now: Date = Date(),
        calendar: Calendar = .current,
        locale: Locale = Locale(identifier: "pt_BR")
    ) -> String {
        let useCache = locale.identifier == defaultLocale.identifier

        if calendar.isDate(date, inSameDayAs: now) {
            return "Hoje, \(timeFormatter(locale: locale, useCache: useCache).string(from: date))"
        }

        let startOfCurrentDay = calendar.startOfDay(for: now)
        let startOfMatchDay = calendar.startOfDay(for: date)

        if let days = calendar.dateComponents([.day], from: startOfCurrentDay, to: startOfMatchDay).day,
           (1..<7).contains(days) {
            let weekday = normalizedWeekday(from: date, locale: locale, useCache: useCache)
            return "\(weekday), \(timeFormatter(locale: locale, useCache: useCache).string(from: date))"
        }

        return fullFormatter(locale: locale, useCache: useCache).string(from: date)
    }

    private static func timeFormatter(locale: Locale, useCache: Bool) -> DateFormatter {
        if useCache { return cachedTimeFormatter }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "HH:mm"
        return formatter
    }

    private static func weekdayFormatter(locale: Locale, useCache: Bool) -> DateFormatter {
        if useCache { return cachedWeekdayFormatter }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "EEE"
        return formatter
    }

    private static func fullFormatter(locale: Locale, useCache: Bool) -> DateFormatter {
        if useCache { return cachedFullFormatter }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "dd.MM HH:mm"
        return formatter
    }

    private static func normalizedWeekday(from date: Date, locale: Locale, useCache: Bool) -> String {
        let weekday = weekdayFormatter(locale: locale, useCache: useCache)
            .string(from: date)
            .replacingOccurrences(of: ".", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return weekday.prefix(1).uppercased() + weekday.dropFirst()
    }
}
