//
//  InsightsView.swift
//  Subly
//

import SwiftUI
import SwiftData

struct InsightsView: View {
    @Query private var subscriptions: [Subscription]

    private var summary: SpendSummary {
        SpendSummary(subscriptions: subscriptions)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if summary.activeCount == 0 {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            totalsCard
                            breakdownCard
                        }
                        .padding(16)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Insights")
        }
        .tint(Theme.accent)
    }

    private var totalsCard: some View {
        HStack(spacing: 12) {
            totalTile(
                title: "Monthly",
                value: Money.string(summary.monthlyTotal, code: summary.currencyCode)
            )
            totalTile(
                title: "Yearly",
                value: Money.string(summary.yearlyTotal, code: summary.currencyCode)
            )
        }
    }

    private func totalTile(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(Theme.textSecondary)
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.accentGradient)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
    }

    private var breakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("By category")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Theme.textPrimary)

            ForEach(summary.byCategory) { item in
                CategoryBar(item: item, currencyCode: summary.currencyCode)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.pie")
                .font(.system(size: 46))
                .foregroundStyle(Theme.textSecondary)
            Text("No data yet")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("Add subscriptions to see how your\nspending breaks down.")
                .font(.system(size: 15))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(40)
    }
}

/// A single animated category row with a proportional bar.
private struct CategoryBar: View {
    let item: SpendSummary.CategorySpend
    let currencyCode: String
    @State private var animatedFraction: Double = 0

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: item.category.symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(item.category.color)
                    .frame(width: 20)
                Text(item.category.label)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(Money.string(item.monthly, code: currencyCode))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("/mo")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Theme.surfaceHigh)
                    Capsule()
                        .fill(item.category.color)
                        .frame(width: max(6, geo.size.width * animatedFraction))
                }
            }
            .frame(height: 8)
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.85)) {
                animatedFraction = item.fraction
            }
        }
        .onChange(of: item.fraction) { _, newValue in
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                animatedFraction = newValue
            }
        }
    }
}
