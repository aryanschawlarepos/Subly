//
//  HomeView.swift
//  Subly
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Subscription.nextPaymentDate, order: .forward)
    private var subscriptions: [Subscription]

    @State private var editingSubscription: Subscription?
    @State private var showingAdd = false

    private var summary: SpendSummary {
        SpendSummary(subscriptions: subscriptions)
    }

    private var upcoming: [Subscription] {
        subscriptions
            .filter { $0.isActive }
            .sorted { $0.nextPaymentDate < $1.nextPaymentDate }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if subscriptions.isEmpty {
                    EmptyStateView { showingAdd = true }
                } else {
                    content
                }
            }
            .navigationTitle("Subscriptions")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Theme.background)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Theme.accent))
                    }
                }
            }
        }
        .tint(Theme.accent)
        .sheet(isPresented: $showingAdd) {
            AddEditSubscriptionView()
        }
        .sheet(item: $editingSubscription) { sub in
            AddEditSubscriptionView(subscription: sub)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 20) {
                SpendHeroCard(summary: summary)

                LazyVStack(spacing: 10) {
                    HStack {
                        Text("Upcoming")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text("\(upcoming.count)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.top, 4)

                    ForEach(upcoming) { sub in
                        Button {
                            editingSubscription = sub
                        } label: {
                            SubscriptionRow(subscription: sub)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                delete(sub)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 30)
        }
    }

    private func delete(_ sub: Subscription) {
        withAnimation {
            context.delete(sub)
        }
    }
}

/// Shown when the user has no subscriptions yet.
private struct EmptyStateView: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Theme.accent.opacity(0.12))
                    .frame(width: 110, height: 110)
                Image(systemName: "creditcard.and.123")
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(Theme.accentGradient)
            }

            VStack(spacing: 8) {
                Text("No subscriptions yet")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("Add your first subscription to start\ntracking your monthly spend.")
                    .font(.system(size: 15))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.textSecondary)
            }

            Button(action: onAdd) {
                Label("Add subscription", systemImage: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.background)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(Theme.accent))
            }
            .padding(.top, 4)
        }
        .padding(40)
    }
}
