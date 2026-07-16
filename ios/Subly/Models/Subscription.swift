//
//  Subscription.swift
//  Subly
//

import Foundation
import SwiftData

/// A single tracked subscription.
@Model
final class Subscription {
    var name: String
    var cost: Double
    var currencyCode: String
    var billingCycleRaw: String
    var categoryRaw: String
    var nextPaymentDate: Date
    var colorHex: UInt32
    var symbolOverride: String?
    var notes: String
    var isActive: Bool
    var createdAt: Date

    init(
        name: String,
        cost: Double,
        currencyCode: String = Locale.current.currency?.identifier ?? "USD",
        billingCycle: BillingCycle = .monthly,
        category: SubscriptionCategory = .other,
        nextPaymentDate: Date = Date(),
        colorHex: UInt32? = nil,
        symbolOverride: String? = nil,
        notes: String = "",
        isActive: Bool = true
    ) {
        self.name = name
        self.cost = cost
        self.currencyCode = currencyCode
        self.billingCycleRaw = billingCycle.rawValue
        self.categoryRaw = category.rawValue
        self.nextPaymentDate = nextPaymentDate
        self.colorHex = colorHex ?? 0
        self.symbolOverride = symbolOverride
        self.notes = notes
        self.isActive = isActive
        self.createdAt = Date()
    }

    var billingCycle: BillingCycle {
        get { BillingCycle(rawValue: billingCycleRaw) ?? .monthly }
        set { billingCycleRaw = newValue.rawValue }
    }

    var category: SubscriptionCategory {
        get { SubscriptionCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    /// Cost normalized to a monthly figure for comparison and totals.
    var monthlyCost: Double {
        cost / billingCycle.monthsPerPeriod
    }

    var yearlyCost: Double {
        monthlyCost * 12
    }
}
