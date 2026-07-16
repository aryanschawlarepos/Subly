//
//  AddEditSubscriptionView.swift
//  Subly
//

import SwiftUI
import SwiftData

/// Sheet for creating a new subscription or editing an existing one.
struct AddEditSubscriptionView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    /// When non-nil, the sheet edits this subscription instead of creating one.
    private let existing: Subscription?

    @State private var name: String
    @State private var costText: String
    @State private var currencyCode: String
    @State private var billingCycle: BillingCycle
    @State private var category: SubscriptionCategory
    @State private var nextPaymentDate: Date
    @State private var notes: String
    @State private var isActive: Bool

    init(subscription: Subscription? = nil) {
        self.existing = subscription
        _name = State(initialValue: subscription?.name ?? "")
        _costText = State(initialValue: subscription.map { $0.cost == 0 ? "" : String(format: "%g", $0.cost) } ?? "")
        _currencyCode = State(initialValue: subscription?.currencyCode ?? (Locale.current.currency?.identifier ?? "USD"))
        _billingCycle = State(initialValue: subscription?.billingCycle ?? .monthly)
        _category = State(initialValue: subscription?.category ?? .streaming)
        _nextPaymentDate = State(initialValue: subscription?.nextPaymentDate ?? Date())
        _notes = State(initialValue: subscription?.notes ?? "")
        _isActive = State(initialValue: subscription?.isActive ?? true)
    }

    private var cost: Double {
        Double(costText.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && cost > 0
    }

    private var monthlyPreview: Double {
        cost / billingCycle.monthsPerPeriod
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    previewCard
                    nameAndCostSection
                    billingSection
                    categorySection
                    dateSection
                    notesSection
                    if existing != nil {
                        activeToggle
                    }
                }
                .padding(16)
                .padding(.bottom, 20)
            }
            .background(Theme.background)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(existing == nil ? "New Subscription" : "Edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .tint(Theme.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.bold)
                        .disabled(!isValid)
                }
            }
        }
        .tint(Theme.accent)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Sections

    private var tint: Color { category.color }

    private var previewCard: some View {
        VStack(spacing: 12) {
            CategoryBadge(symbol: category.symbol, color: tint, size: 60)
            VStack(spacing: 3) {
                Text(name.isEmpty ? "Subscription name" : name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(name.isEmpty ? Theme.textSecondary : Theme.textPrimary)
                Text(cost > 0
                     ? "\(Money.string(monthlyPreview, code: currencyCode)) / month"
                     : "Enter a price")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Theme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(RadialGradient(colors: [tint.opacity(0.16), .clear],
                                             center: .top, startRadius: 0, endRadius: 180))
                )
        )
        .animation(.easeInOut(duration: 0.25), value: category)
    }

    private var nameAndCostSection: some View {
        FieldGroup(title: "Details") {
            LabeledField(label: "Name") {
                TextField("e.g. Netflix", text: $name)
                    .textInputAutocapitalization(.words)
                    .foregroundStyle(Theme.textPrimary)
            }
            Divider().overlay(Theme.hairline)
            LabeledField(label: "Price") {
                HStack {
                    TextField("0.00", text: $costText)
                        .keyboardType(.decimalPad)
                        .foregroundStyle(Theme.textPrimary)
                    Menu {
                        ForEach(CurrencyOptions.codes, id: \.self) { code in
                            Button(code) { currencyCode = code }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(currencyCode)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Theme.accent.opacity(0.12)))
                    }
                }
            }
        }
    }

    private var billingSection: some View {
        FieldGroup(title: "Billing cycle") {
            let columns = [GridItem(.adaptive(minimum: 100), spacing: 8)]
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(BillingCycle.allCases) { cycle in
                    SelectChip(
                        title: cycle.label,
                        isSelected: billingCycle == cycle,
                        tint: Theme.accent
                    ) {
                        billingCycle = cycle
                    }
                }
            }
        }
    }

    private var categorySection: some View {
        FieldGroup(title: "Category") {
            let columns = [GridItem(.adaptive(minimum: 108), spacing: 8)]
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(SubscriptionCategory.allCases) { cat in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { category = cat }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: cat.symbol)
                                .font(.system(size: 13, weight: .semibold))
                            Text(cat.label)
                                .font(.system(size: 13, weight: .semibold))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .foregroundStyle(category == cat ? cat.color : Theme.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 11)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(category == cat ? cat.color.opacity(0.16) : Theme.surfaceHigh)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(category == cat ? cat.color.opacity(0.5) : .clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var dateSection: some View {
        FieldGroup(title: "Next payment") {
            DatePicker("", selection: $nextPaymentDate, displayedComponents: .date)
                .datePickerStyle(.graphical)
                .tint(Theme.accent)
                .labelsHidden()
        }
    }

    private var notesSection: some View {
        FieldGroup(title: "Notes") {
            TextField("Optional notes", text: $notes, axis: .vertical)
                .lineLimit(2...4)
                .foregroundStyle(Theme.textPrimary)
        }
    }

    private var activeToggle: some View {
        FieldGroup(title: "Status") {
            Toggle(isOn: $isActive) {
                Text("Active")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
            }
            .tint(Theme.accent)
        }
    }

    // MARK: - Persistence

    private func save() {
        guard isValid else { return }
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        if let existing {
            existing.name = trimmedName
            existing.cost = cost
            existing.currencyCode = currencyCode
            existing.billingCycle = billingCycle
            existing.category = category
            existing.nextPaymentDate = nextPaymentDate
            existing.notes = notes
            existing.isActive = isActive
        } else {
            let sub = Subscription(
                name: trimmedName,
                cost: cost,
                currencyCode: currencyCode,
                billingCycle: billingCycle,
                category: category,
                nextPaymentDate: nextPaymentDate,
                notes: notes,
                isActive: isActive
            )
            context.insert(sub)
        }
        dismiss()
    }
}

// MARK: - Reusable field building blocks

/// A titled group of form fields on an elevated surface.
private struct FieldGroup<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(Theme.textSecondary)
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 12) {
                content
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Theme.hairline, lineWidth: 1)
            )
        }
    }
}

/// A horizontal label + trailing input row.
private struct LabeledField<Content: View>: View {
    let label: String
    @ViewBuilder let content: Content

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
                .frame(width: 60, alignment: .leading)
            content
                .font(.system(size: 15, weight: .medium))
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

/// A selectable pill used for the billing cycle grid.
private struct SelectChip: View {
    let title: String
    let isSelected: Bool
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(isSelected ? Theme.background : Theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isSelected ? tint : Theme.surfaceHigh)
                )
        }
        .buttonStyle(.plain)
    }
}
