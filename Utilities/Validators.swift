import Foundation

/// Reusable form validation helpers. Each returns an error message or `nil` when valid.
enum Validators {

    static func emailError(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "Email is required." }
        let pattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return trimmed.range(of: pattern, options: .regularExpression) == nil ? "Enter a valid email address." : nil
    }

    static func passwordError(_ value: String) -> String? {
        if value.isEmpty { return "Password is required." }
        return value.count < 6 ? "Password must be at least 6 characters." : nil
    }

    static func requiredError(_ value: String, field: String, minLength: Int = 1) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "\(field) is required." }
        return trimmed.count < minLength ? "\(field) must be at least \(minLength) characters." : nil
    }

    /// Parses a user-typed amount ("1,25,000.50") into a Double.
    static func parseAmount(_ value: String) -> Double? {
        let cleaned = value
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "₹", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let amount = Double(cleaned), amount.isFinite else { return nil }
        return amount
    }

    static func amountError(_ value: String, field: String, allowZero: Bool = false) -> String? {
        guard let amount = parseAmount(value) else { return "Enter a valid \(field.lowercased())." }
        if amount < 0 || (!allowZero && amount == 0) { return "\(field) must be greater than zero." }
        return nil
    }
}
