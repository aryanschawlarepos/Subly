//
//  SubscriptionRow.swift
//  Subly
//

import SwiftUI

/// A single subscription card in the list.
struct SubscriptionRow: View {
    let subscription: Subscription

    private var tint: Color {
        subscription.colorHex == 0 ? subscription.category.color : Color(hex: subscription.colorHex)
    }

    private var symbol: String {
        subscription.symbolOverride ?? subscription.category.symbol
    }

    var body: some View {
        HStack(spacing: 14) {
            CategoryBadge(symbol: symbol, color: tint)

            VStack(alignment: .leading, spacing: 3) {
                Text(subscription.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(subscription.category.label)
                        .foregroundStyle(Theme.textSecondary)
                    Circle()
                        .fill(Theme.textSecondary.opacity(0.5))
                        .frame(width: 3, height: 3)
                    Text(subscription.nextPaymentDate.relativeLabel)
                        .foregroundStyle(
                            subscription.nextPaymentDate.daysFromNow <= 3 ? tint : Theme.textSecondary
                        )
                }
                .font(.system(size: 12.5, weight: .medium))
                .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text(Money.string(subscription.cost, code: subscription.currencyCode))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(subscription.billingCycle.shortSuffix)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
        .opacity(subscription.isActive ? 1 : 0.5)
    }
}
