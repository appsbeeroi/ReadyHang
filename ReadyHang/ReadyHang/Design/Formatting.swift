import Foundation

extension Calendar {
    static var app: Calendar {
        var calendar = Calendar.current
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.firstWeekday = Calendar.current.firstWeekday
        return calendar
    }
}

extension Date {
    var dayStart: Date {
        Calendar.app.startOfDay(for: self)
    }

    var monthStart: Date {
        let parts = Calendar.app.dateComponents([.year, .month], from: self)
        return Calendar.app.date(from: parts) ?? self
    }

    func adding(days: Int) -> Date {
        Calendar.app.date(byAdding: .day, value: days, to: self) ?? self
    }

    func adding(months: Int) -> Date {
        Calendar.app.date(byAdding: .month, value: months, to: self) ?? self
    }

    func days(until other: Date) -> Int {
        Calendar.app.dateComponents([.day], from: dayStart, to: other.dayStart).day ?? 0
    }

    func isSameDay(as other: Date) -> Bool {
        Calendar.app.isDate(self, inSameDayAs: other)
    }

    var shortDay: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).month(.abbreviated).day())
    }

    var weekdayDay: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.abbreviated).month(.abbreviated).day())
    }

    var longDay: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.wide).month(.wide).day())
    }

    var monthTitle: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).month(.wide))
    }

    var yearTitle: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).year())
    }

    var dayNumber: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).day())
    }

    var weekdayShort: String {
        formatted(.dateTime.locale(Locale(identifier: "en_US")).weekday(.abbreviated))
    }
}

extension Double {
    var money: String {
        formatted(.currency(code: Locale.current.currency?.identifier ?? "USD").locale(Locale(identifier: "en_US")))
    }
}

extension Int {
    func plural(_ word: String) -> String {
        self == 1 ? "1 \(word)" : "\(self) \(word)s"
    }
}

extension String {
    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum MoneyInput {
    static func parse(_ text: String) -> Double? {
        let cleaned = text.replacingOccurrences(of: ",", with: ".").filter { $0.isNumber || $0 == "." }
        guard !cleaned.isEmpty else { return nil }
        return Double(cleaned)
    }

    static func text(_ value: Double?) -> String {
        guard let value else { return "" }
        return value.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(value)) : String(format: "%.2f", value)
    }
}
