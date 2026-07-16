//
//  BillingCycle.swift
//  Subly
//

import Foundation

/// How often a subscription is billed. Used to normalize costs to a monthly figure.
enum BillingCycle: String, Codable, CaseIterable, Identifiable {
    case weekly
    case monthly
    case quarterly
    case biannually
    case yearly

    var id: String { rawValue }

    var label: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .quarterly: return "Quarterly"
        case .biannually: return "Every 6 months"
        case .yearly: return "Yearly"
        }
    }

    /// Short suffix shown next to a price, e.g. "/mo".
    var shortSuffix: String {
        switch self {
        case .weekly: return "/wk"
        case .monthly: return "/mo"
        case .quarterly: return "/qtr"
        case .biannually: return "/6mo"
        case .yearly: return "/yr"
        }
    }

    /// Number of months in one billing period.
    var monthsPerPeriod: Double {
        switch self {
        case .weekly: return 12.0 / 52.0
        case .monthly: return 1
        case .quarterly: return 3
        case .biannually: return 6
        case .yearly: return 12
        }
    }

    /// The `Calendar.Component` and value used to advance to the next payment date.
    func nextDate(from date: Date, calendar: Calendar = .current) -> Date {
        switch self {
        case .weekly:
            return calendar.date(byAdding: .day, value: 7, to: date) ?? date
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: date) ?? date
        case .biannually:
            return calendar.date(byAdding: .month, value: 6, to: date) ?? date
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: date) ?? date
        }
    }
}
