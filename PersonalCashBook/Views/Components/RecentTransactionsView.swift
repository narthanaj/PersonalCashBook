//
//  RecentTransactionsView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI

struct RecentTransactionsView: View {
    let transactions: [Transaction]
    let viewModel: DashboardViewModel
    let onViewAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Recent Transactions")
                    .font(.headline)

                Spacer()

                if !transactions.isEmpty {
                    Button(action: onViewAll) {
                        Text("View All")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
            }

            if transactions.isEmpty {
                emptyState
            } else {
                VStack(spacing: 12) {
                    ForEach(transactions) { transaction in
                        RecentTransactionRow(transaction: transaction, viewModel: viewModel)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text("No transactions yet")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

struct RecentTransactionRow: View {
    let transaction: Transaction
    let viewModel: DashboardViewModel

    var body: some View {
        HStack(spacing: 12) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: categoryIcon)
                    .foregroundColor(categoryColor)
                    .font(.system(size: 18))
            }

            // Transaction Info
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.note ?? transaction.category)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)

                HStack(spacing: 4) {
                    Text(transaction.category)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text("•")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(formattedDate(transaction.date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text(viewModel.formattedAmount(transaction.amount))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(transaction.type == .income ? .green : .red)

                Text(transaction.paymentMode.rawValue)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color(.systemGray5))
                    .cornerRadius(4)
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var categoryIcon: String {
        Category.predefinedCategories.first(where: { $0.name == transaction.category })?.icon ?? "tag.fill"
    }

    private var categoryColor: Color {
        if let category = Category.predefinedCategories.first(where: { $0.name == transaction.category }) {
            return Color(hex: category.color)
        }
        return .blue
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

#Preview {
    RecentTransactionsView(
        transactions: [
            Transaction(
                userId: "test",
                type: .expense,
                amount: 45.99,
                category: "Food & Dining",
                paymentMode: .cash,
                date: Date(),
                note: "Lunch at restaurant"
            ),
            Transaction(
                userId: "test",
                type: .income,
                amount: 1000,
                category: "Salary",
                paymentMode: .bankTransfer,
                date: Date(),
                note: "Monthly salary"
            ),
            Transaction(
                userId: "test",
                type: .expense,
                amount: 120,
                category: "Shopping",
                paymentMode: .card,
                date: Date(),
                note: "Groceries"
            )
        ],
        viewModel: DashboardViewModel(),
        onViewAll: {}
    )
    .padding()
}
