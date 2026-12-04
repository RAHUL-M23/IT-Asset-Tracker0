import Foundation

enum Formatters {
    private static let locale = Locale(identifier: "en_IN")

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "INR"
        formatter.locale = locale
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "dd MMM yyyy"
        return formatter
    }()

    private static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "dd MMM yyyy, hh:mm a"
        return formatter
    }()

    /// Formats an amount as Indian Rupees, e.g. ₹1,99,900.
    static func rupees(_ value: Double) -> String {
        currencyFormatter.string(from: NSNumber(value: value)) ?? "₹\(Int(value))"
    }

    static func date(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }

    static func dateTime(_ date: Date) -> String {
        dateTimeFormatter.string(from: date)
    }

    /// "12 Mar 2025 – Ongoing" style range.
    static func range(from start: Date, to end: Date?) -> String {
        "\(date(start)) – \(end.map(date) ?? "Ongoing")"
    }
}
