//
//  DashboardViewModel.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var budgets: [Budget] = []
    @Published var budgetProgress: [BudgetProgress] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showError = false

    // Dashboard Statistics
    @Published var currentBalance: Decimal = 0
    @Published var monthlyIncome: Decimal = 0
    @Published var monthlyExpense: Decimal = 0
    @Published var recentTransactions: [Transaction] = []

    private let transactionService = TransactionService()
    private let budgetService = BudgetService()
    private let reportService = ReportService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        setupBindings()
        startListening()
    }

    private func setupBindings() {
        // Observe transactions
        transactionService.$transactions
            .receive(on: DispatchQueue.main)
            .sink { [weak self] transactions in
                self?.transactions = transactions
                self?.updateDashboardData()
            }
            .store(in: &cancellables)

        // Observe budgets
        budgetService.$budgets
            .receive(on: DispatchQueue.main)
            .sink { [weak self] budgets in
                self?.budgets = budgets
                self?.updateBudgetProgress()
            }
            .store(in: &cancellables)

        transactionService.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: &$isLoading)
    }

    func startListening() {
        transactionService.startListening()
        budgetService.startListening()
    }

    private func updateDashboardData() {
        // Calculate current balance (all time)
        let totalIncome = transactions
            .filter { $0.type == .income }
            .reduce(Decimal.zero) { $0 + $1.amount }

        let totalExpense = transactions
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }

        currentBalance = totalIncome - totalExpense

        // Calculate monthly income and expense
        let currentMonthPeriod = reportService.getCurrentMonthPeriod()
        let monthlyTransactions = transactions.filter { currentMonthPeriod.contains($0.date) }

        monthlyIncome = monthlyTransactions
            .filter { $0.type == .income }
            .reduce(Decimal.zero) { $0 + $1.amount }

        monthlyExpense = monthlyTransactions
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }

        // Get recent transactions (last 5)
        recentTransactions = Array(transactions.prefix(5))

        // Update budget progress
        updateBudgetProgress()
    }

    private func updateBudgetProgress() {
        budgetProgress = budgetService.calculateAllBudgetProgress(transactions: transactions)
    }

    // MARK: - Budget Alerts

    var budgetAlerts: [BudgetProgress] {
        let now = Date()
        return budgetProgress.filter { progress in
            // Only active budgets with warnings or exceeded
            progress.budget.startDate <= now &&
            progress.budget.endDate >= now &&
            (progress.status == .warning || progress.status == .exceeded)
        }
    }

    var hasActiveBudgets: Bool {
        let now = Date()
        return budgets.contains { budget in
            budget.startDate <= now && budget.endDate >= now
        }
    }

    // MARK: - Quick Stats

    var monthlyBalance: Decimal {
        monthlyIncome - monthlyExpense
    }

    var expenseChangePercentage: Double {
        let lastMonthPeriod = reportService.getLastMonthPeriod()
        let lastMonthTransactions = transactions.filter { lastMonthPeriod.contains($0.date) }

        let lastMonthExpense = lastMonthTransactions
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }

        guard lastMonthExpense > 0 else { return 0 }

        let change = monthlyExpense - lastMonthExpense
        let percentage = (Double(truncating: change as NSDecimalNumber) / Double(truncating: lastMonthExpense as NSDecimalNumber)) * 100

        return percentage
    }

    // MARK: - Formatting Helpers

    func formattedAmount(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }

    func formattedPercentage(_ percentage: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 1
        return formatter.string(from: NSNumber(value: percentage / 100)) ?? "0%"
    }

    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    // MARK: - Category Summary for Current Month

    func topSpendingCategories(limit: Int = 3) -> [CategoryBreakdown] {
        let currentMonthPeriod = reportService.getCurrentMonthPeriod()
        let monthlyTransactions = transactions.filter { currentMonthPeriod.contains($0.date) }
        let breakdown = reportService.calculateCategoryBreakdown(transactions: monthlyTransactions)
        return Array(breakdown.prefix(limit))
    }

    // MARK: - Refresh

    func refresh() {
        startListening()
    }
}
