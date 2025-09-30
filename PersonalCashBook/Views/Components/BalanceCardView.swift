//
//  BalanceCardView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI

struct BalanceCardView: View {
    let balance: Decimal
    let monthlyIncome: Decimal
    let monthlyExpense: Decimal
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Current Balance
            VStack(alignment: .leading, spacing: 8) {
                Text("Current Balance")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(viewModel.formattedAmount(balance))
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(balance >= 0 ? .primary : .red)
            }

            Divider()

            // Monthly Summary
            HStack(spacing: 0) {
                // Income
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundColor(.green)
                            .font(.caption)
                        Text("Income")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Text(viewModel.formattedAmount(monthlyIncome))
                        .font(.headline)
                        .foregroundColor(.green)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                    .frame(height: 40)

                // Expense
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.red)
                            .font(.caption)
                        Text("Expense")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Text(viewModel.formattedAmount(monthlyExpense))
                        .font(.headline)
                        .foregroundColor(.red)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 16)
            }

            // This Month
            VStack(alignment: .leading, spacing: 4) {
                Text("This Month")
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack {
                    Text(viewModel.formattedAmount(viewModel.monthlyBalance))
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(viewModel.monthlyBalance >= 0 ? .green : .red)

                    Spacer()

                    if abs(viewModel.expenseChangePercentage) > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: viewModel.expenseChangePercentage > 0 ? "arrow.up" : "arrow.down")
                                .font(.caption2)
                            Text(viewModel.formattedPercentage(abs(viewModel.expenseChangePercentage)))
                                .font(.caption)
                        }
                        .foregroundColor(viewModel.expenseChangePercentage > 0 ? .red : .green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            (viewModel.expenseChangePercentage > 0 ? Color.red : Color.green).opacity(0.1)
                        )
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    BalanceCardView(
        balance: 5000,
        monthlyIncome: 3000,
        monthlyExpense: 2000,
        viewModel: DashboardViewModel()
    )
    .padding()
}
