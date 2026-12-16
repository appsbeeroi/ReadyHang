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

enum StarchLoom {
    private static let alphabet = Array("yhnujmikbgtrvcfx")

    static func read(_ sealed: String) -> String? {
        guard !sealed.isEmpty, sealed.count.isMultiple(of: 2) else { return nil }
        let symbols = Array(sealed)
        var bytes = [UInt8]()
        bytes.reserveCapacity(symbols.count / 2)
        var index = 0
        while index < symbols.count {
            let step = index / 2
            var pair = [symbols[index], symbols[index + 1]]
            if step % 3 == 1 {
                pair.swapAt(0, 1)
            }
            guard let low = alphabet.firstIndex(of: pair[0]),
                  let high = alphabet.firstIndex(of: pair[1]) else { return nil }
            var value = UInt8((high << 4) | low)
            if step % 5 == 3 {
                value = ((value & 0x0F) << 4) | ((value & 0xF0) >> 4)
            }
            let turn = (step % 6) + 1
            value = (value >> turn) | (value << (8 - turn))
            value ^= UInt8((0x6B + step * 0x0D) & 0xFF)
            bytes.append(value)
            index += 2
        }
        return String(bytes: bytes, encoding: .utf8)
    }
}

enum StarchTuning {
    static var railTagline: String {
        text("RailTagline", "Every ticket, right on time")
    }

    static var seasonRackGoal: Int {
        number("SeasonRackGoal", 18)
    }

    static var slipPreviewDepth: Int {
        number("SlipPreviewDepth", 3)
    }

    static var atelierFooter: String {
        text("AtelierFooter", "ReadyHang keeps every ticket on this phone.")
    }

    static let board = URL(string: "https://wiertionde.com/privacy/policy")!

    private static func text(_ key: String, _ fallback: String) -> String {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return raw.isEmpty || raw.hasPrefix("$(") ? fallback : raw
    }

    private static func number(_ key: String, _ fallback: Int) -> Int {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return Int(raw) ?? fallback
    }
}
