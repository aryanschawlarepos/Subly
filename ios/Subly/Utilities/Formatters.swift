//
//  Formatters.swift
//  Subly
//

import Foundation

enum Money {
    /// Format an amount with the given currency code. Drops decimals for whole numbers.
    static func string(_ amount: Double, code: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = amount.rounded() == amount ? 0 : 2
        formatter.minimumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
}

extension Date {
    /// Whole calendar days from now until this date (negative if in the past).
    var daysFromNow: Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: self)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    /// A friendly relative label, e.g. "Today", "Tomorrow", "in 5 days".
    var relativeLabel: String {
        let days = daysFromNow
        switch days {
        case ..<0: return "Overdue"
        case 0: return "Today"
        case 1: return "Tomorrow"
        case 2...6: return "in \(days) days"
        default:
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return formatter.string(from: self)
        }
    }
}

/// Common ISO currency codes offered in the picker.
enum CurrencyOptions {
    static let codes: [String] = ["USD", "EUR", "GBP", "CAD", "AUD", "JPY", "INR", "BRL", "CHF", "CNY", "SEK", "NOK", "MXN", "ZAR", "SGD"]

    static func symbol(for code: String) -> String {
        let locale = Locale.availableIdentifiers
            .lazy
            .map { Locale(identifier: $0) }
            .first { $0.currency?.identifier == code }
        return locale?.currencySymbol ?? code
    }
}
