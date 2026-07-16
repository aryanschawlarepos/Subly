//
//  SpendHeroCard.swift
//  Subly
//

import SwiftUI

/// The large monthly-spend hero shown at the top of the home screen.
struct SpendHeroCard: View {
    let summary: SpendSummary
    /// Animated value that counts up to the monthly total.
    @State private var animatedValue: Double = 0

    private var isYearlyShown: Bool { false }

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Text("MONTHLY SPEND")
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1.6)
                    .foregroundStyle(Theme.textSecondary)

                Text(Money.string(animatedValue, code: summary.currencyCode))
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.accentGradient)
                    .contentTransition(.numericText(value: animatedValue))
                    .monospacedDigit()
            }

            HStack(spacing: 0) {
                statPill(
                    value: Money.string(summary.yearlyTotal, code: summary.currencyCode),
                    label: "Per year"
                )
                Divider()
                    .frame(height: 34)
                    .overlay(Theme.hairline)
                statPill(
                    value: "\(summary.activeCount)",
                    label: summary.activeCount == 1 ? "Subscription" : "Subscriptions"
                )
            }
        }
        .padding(.vertical, 26)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Theme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(
                            RadialGradient(
                                colors: [Theme.accent.opacity(0.14), .clear],
                                center: .top,
                                startRadius: 0,
                                endRadius: 260
                            )
                        )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Theme.hairline, lineWidth: 1)
        )
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) {
                animatedValue = summary.monthlyTotal
            }
        }
        .onChange(of: summary.monthlyTotal) { _, newValue in
            withAnimation(.easeOut(duration: 0.5)) {
                animatedValue = newValue
            }
        }
    }

    private func statPill(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
