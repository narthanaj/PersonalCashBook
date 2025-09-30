//
//  BudgetSummaryView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI

struct BudgetSummaryView: View {
    let budgetProgress: [BudgetProgress]
    let viewModel: DashboardViewModel
    let onViewAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Budget Overview")
                    .font(.headline)

                Spacer()

                if !budgetProgress.isEmpty {
                    Button(action: onViewAll) {
                        Text("View All")
                            .font(.subheadline)
                            .foregroundColor(.blue)
                    }
                }
            }

            if budgetProgress.isEmpty {
                emptyState
            } else {
                VStack(spacing: 12) {
                    ForEach(budgetProgress.prefix(3)) { progress in
                        BudgetSummaryRow(progress: progress, viewModel: viewModel)
                    }
                }

                // Budget alerts
                if !viewModel.budgetAlerts.isEmpty {
                    alertsSection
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
            Image(systemName: "chart.bar")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text("No budgets set")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Button(action: onViewAll) {
                Text("Create Budget")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    private var alertsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundColor(.orange)

                Text("Budget Alerts")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.orange)
            }

            VStack(spacing: 6) {
                ForEach(viewModel.budgetAlerts.prefix(2)) { alert in
                    HStack {
                        Text(alert.budget.category)
                            .font(.caption)

                        Spacer()

                        Text("\(Int(alert.percentage * 100))% used")
                            .font(.caption)
                            .foregroundColor(alert.status == .exceeded ? .red : .orange)
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(Color(.systemGray6))
                    .cornerRadius(6)
                }
            }
        }
        .padding(12)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
    }
}

struct BudgetSummaryRow: View {
    let progress: BudgetProgress
    let viewModel: DashboardViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: categoryIcon)
                        .foregroundColor(categoryColor)
                        .font(.caption)

                    Text(progress.budget.category)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                Spacer()

                Text("\(Int(progress.percentage * 100))%")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(statusColor)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray4))
                        .frame(height: 6)
                        .cornerRadius(3)

                    Rectangle()
                        .fill(statusColor)
                        .frame(
                            width: min(geometry.size.width * CGFloat(progress.percentage), geometry.size.width),
                            height: 6
                        )
                        .cornerRadius(3)
                        .animation(.easeInOut(duration: 0.5), value: progress.percentage)
                }
            }
            .frame(height: 6)

            HStack {
                Text(viewModel.formattedAmount(progress.spent))
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Text("of")
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Text(viewModel.formattedAmount(progress.budget.amount))
                    .font(.caption2)
                    .foregroundColor(.secondary)

                Spacer()

                if progress.remaining >= 0 {
                    Text("\(viewModel.formattedAmount(progress.remaining)) left")
                        .font(.caption2)
                        .foregroundColor(.green)
                } else {
                    Text("\(viewModel.formattedAmount(abs(progress.remaining))) over")
                        .font(.caption2)
                        .foregroundColor(.red)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var categoryIcon: String {
        Category.predefinedCategories.first(where: { $0.name == progress.budget.category })?.icon ?? "tag.fill"
    }

    private var categoryColor: Color {
        if let category = Category.predefinedCategories.first(where: { $0.name == progress.budget.category }) {
            return Color(hex: category.color)
        }
        return .blue
    }

    private var statusColor: Color {
        switch progress.status {
        case .onTrack:
            return .green
        case .warning:
            return .orange
        case .exceeded:
            return .red
        }
    }
}

#Preview {
    BudgetSummaryView(
        budgetProgress: [
            BudgetProgress(
                budget: Budget(
                    userId: "test",
                    category: "Food & Dining",
                    amount: 500,
                    period: .monthly,
                    startDate: Date(),
                    endDate: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
                    alertThreshold: 0.8
                ),
                spent: 350,
                remaining: 150,
                percentage: 0.7,
                status: .onTrack
            ),
            BudgetProgress(
                budget: Budget(
                    userId: "test",
                    category: "Shopping",
                    amount: 300,
                    period: .monthly,
                    startDate: Date(),
                    endDate: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
                    alertThreshold: 0.8
                ),
                spent: 250,
                remaining: 50,
                percentage: 0.83,
                status: .warning
            )
        ],
        viewModel: DashboardViewModel(),
        onViewAll: {}
    )
    .padding()
}
