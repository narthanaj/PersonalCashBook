//
//  BudgetProgressView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI

struct BudgetProgressView: View {
    let progress: BudgetProgress
    let viewModel: BudgetViewModel

    var body: some View {
        VStack(spacing: 16) {
            headerSection
            progressBar
            statsSection
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    // MARK: - Header Section

    private var headerSection: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: categoryIcon)
                    .font(.system(size: 24))
                    .foregroundColor(categoryColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(progress.budget.category)
                    .font(.headline)

                Text("\(progress.budget.period.rawValue) Budget")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: progress.status.icon)
                        .font(.caption)
                    Text(progress.status.title)
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .foregroundColor(statusColor)

                Text(viewModel.formattedPercentage(progress.percentage))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                Rectangle()
                    .fill(Color(.systemGray4))
                    .frame(height: 12)
                    .cornerRadius(6)

                // Progress
                Rectangle()
                    .fill(progressGradient)
                    .frame(width: min(geometry.size.width * CGFloat(progress.percentage), geometry.size.width), height: 12)
                    .cornerRadius(6)
                    .animation(.easeInOut(duration: 0.5), value: progress.percentage)

                // Alert threshold indicator
                if progress.percentage < 1.0 {
                    Rectangle()
                        .fill(Color.orange.opacity(0.5))
                        .frame(width: 2, height: 16)
                        .offset(x: geometry.size.width * CGFloat(progress.budget.alertThreshold))
                }
            }
        }
        .frame(height: 12)
    }

    // MARK: - Stats Section

    private var statsSection: some View {
        HStack(spacing: 0) {
            statItem(
                title: "Budget",
                amount: viewModel.formattedAmount(progress.budget.amount),
                color: .blue
            )

            Divider()
                .frame(height: 40)

            statItem(
                title: "Spent",
                amount: viewModel.formattedAmount(progress.spent),
                color: .red
            )

            Divider()
                .frame(height: 40)

            statItem(
                title: "Remaining",
                amount: viewModel.formattedAmount(progress.remaining),
                color: progress.remaining >= 0 ? .green : .red
            )
        }
    }

    private func statItem(title: String, amount: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text(amount)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helper Properties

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

    private var progressGradient: LinearGradient {
        switch progress.status {
        case .onTrack:
            return LinearGradient(
                colors: [.green, .green.opacity(0.8)],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .warning:
            return LinearGradient(
                colors: [.orange, .orange.opacity(0.8)],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .exceeded:
            return LinearGradient(
                colors: [.red, .red.opacity(0.8)],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
}

// MARK: - Compact Budget Progress Card

struct BudgetProgressCard: View {
    let progress: BudgetProgress
    let viewModel: BudgetViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: categoryIcon)
                        .foregroundColor(categoryColor)
                    Text(progress.budget.category)
                        .font(.headline)
                }

                Spacer()

                Text(viewModel.formattedPercentage(progress.percentage))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(statusColor)
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray4))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(statusColor)
                        .frame(width: min(geometry.size.width * CGFloat(progress.percentage), geometry.size.width), height: 8)
                        .cornerRadius(4)
                        .animation(.easeInOut(duration: 0.5), value: progress.percentage)
                }
            }
            .frame(height: 8)

            HStack {
                Text(viewModel.formattedAmount(progress.spent))
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text("of")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(viewModel.formattedAmount(progress.budget.amount))
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                if progress.remaining >= 0 {
                    Text("\(viewModel.formattedAmount(progress.remaining)) left")
                        .font(.caption)
                        .foregroundColor(.green)
                } else {
                    Text("\(viewModel.formattedAmount(abs(progress.remaining))) over")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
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
    VStack(spacing: 20) {
        BudgetProgressView(
            progress: BudgetProgress(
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
            viewModel: BudgetViewModel()
        )
        .padding()

        BudgetProgressCard(
            progress: BudgetProgress(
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
            ),
            viewModel: BudgetViewModel()
        )
        .padding()
    }
}
