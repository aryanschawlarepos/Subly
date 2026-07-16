//
//  SpendSummary.swift
//  Subly
//

import SwiftUI

/// Aggregated spend information derived from a list of subscriptions.
struct SpendSummary {
    let monthlyTotal: Double
    let yearlyTotal: Double
    let activeCount: Int
    let currencyCode: String
    let byCategory: [CategorySpend]

    struct CategorySpend: Identifiable {
        var id: String { category.rawValue }
        let category: SubscriptionCategory
        let monthly: Double
        let count: Int
        var fraction: Double
    }

    /// Build a summary. Amounts are naively summed using the most common currency
    /// (mixed-currency handling is intentionally simple for this version).
    init(subscriptions: [Subscription]) {
        let active = subscriptions.filter { $0.isActive }
        let monthly = active.reduce(0) { $0 + $1.monthlyCost }
        self.monthlyTotal = monthly
        self.yearlyTotal = monthly * 12
        self.activeCount = active.count

        // Pick the most frequently used currency as the display currency.
        let counts = Dictionary(grouping: active, by: { $0.currencyCode })
            .mapValues { $0.count }
        self.currencyCode = counts.max { $0.value < $1.value }?.key
            ?? (Locale.current.currency?.identifier ?? "USD")

        var grouped: [SubscriptionCategory: (Double, Int)] = [:]
        for sub in active {
            let current = grouped[sub.category] ?? (0, 0)
            grouped[sub.category] = (current.0 + sub.monthlyCost, current.1 + 1)
        }
        self.byCategory = grouped
            .map { key, value in
                CategorySpend(
                    category: key,
                    monthly: value.0,
                    count: value.1,
                    fraction: monthly > 0 ? value.0 / monthly : 0
                )
            }
            .sorted { $0.monthly > $1.monthly }
    }
}
