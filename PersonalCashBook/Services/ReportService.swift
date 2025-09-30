//
//  ReportService.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine

@MainActor
class ReportService: ObservableObject {

    // MARK: - Summary Statistics

    func generateSummary(transactions: [Transaction], period: DateInterval) -> FinancialSummary {
        let filteredTransactions = filterTransactions(transactions, for: period)

        let totalIncome = filteredTransactions
            .filter { $0.type == .income }
            .reduce(Decimal.zero) { $0 + $1.amount }

        let totalExpense = filteredTransactions
            .filter { $0.type == .expense }
            .reduce(Decimal.zero) { $0 + $1.amount }

        let balance = totalIncome - totalExpense

        let categoryBreakdown = calculateCategoryBreakdown(transactions: filteredTransactions)
        let paymentModeBreakdown = calculatePaymentModeBreakdown(transactions: filteredTransactions)

        return FinancialSummary(
            period: period,
            totalIncome: totalIncome,
            totalExpense: totalExpense,
            balance: balance,
            transactionCount: filteredTransactions.count,
            categoryBreakdown: categoryBreakdown,
            paymentModeBreakdown: paymentModeBreakdown
        )
    }

    // MARK: - Category Analysis

    func calculateCategoryBreakdown(transactions: [Transaction]) -> [CategoryBreakdown] {
        let expenses = transactions.filter { $0.type == .expense }

        var categoryTotals: [String: Decimal] = [:]
        for transaction in expenses {
            categoryTotals[transaction.category, default: 0] += transaction.amount
        }

        let totalExpense = categoryTotals.values.reduce(0, +)

        return categoryTotals.map { category, amount in
            let percentage = totalExpense > 0 ? Double(truncating: amount as NSDecimalNumber) / Double(truncating: totalExpense as NSDecimalNumber) : 0
            return CategoryBreakdown(
                category: category,
                amount: amount,
                percentage: percentage,
                transactionCount: expenses.filter { $0.category == category }.count
            )
        }.sorted { $0.amount > $1.amount }
    }

    func calculatePaymentModeBreakdown(transactions: [Transaction]) -> [PaymentModeBreakdown] {
        var paymentModeTotals: [PaymentMode: Decimal] = [:]
        for transaction in transactions {
            paymentModeTotals[transaction.paymentMode, default: 0] += transaction.amount
        }

        let total = paymentModeTotals.values.reduce(0, +)

        return paymentModeTotals.map { mode, amount in
            let percentage = total > 0 ? Double(truncating: amount as NSDecimalNumber) / Double(truncating: total as NSDecimalNumber) : 0
            return PaymentModeBreakdown(
                paymentMode: mode,
                amount: amount,
                percentage: percentage
            )
        }.sorted { $0.amount > $1.amount }
    }

    // MARK: - Trend Analysis

    func calculateMonthlyTrend(transactions: [Transaction], months: Int = 6) -> [MonthlyTrend] {
        let calendar = Calendar.current
        let now = Date()

        var trends: [MonthlyTrend] = []

        for monthOffset in (0..<months).reversed() {
            guard let startDate = calendar.date(byAdding: .month, value: -monthOffset, to: now),
                  let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: startDate)),
                  let monthEnd = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: monthStart) else {
                continue
            }

            let period = DateInterval(start: monthStart, end: monthEnd)
            let monthTransactions = filterTransactions(transactions, for: period)

            let income = monthTransactions
                .filter { $0.type == .income }
                .reduce(Decimal.zero) { $0 + $1.amount }

            let expense = monthTransactions
                .filter { $0.type == .expense }
                .reduce(Decimal.zero) { $0 + $1.amount }

            trends.append(MonthlyTrend(
                month: monthStart,
                income: income,
                expense: expense,
                balance: income - expense
            ))
        }

        return trends
    }

    // MARK: - Helper Methods

    private func filterTransactions(_ transactions: [Transaction], for period: DateInterval) -> [Transaction] {
        return transactions.filter { period.contains($0.date) }
    }

    func getCurrentMonthPeriod() -> DateInterval {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: now)

        guard let startDate = calendar.date(from: components),
              let endDate = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startDate) else {
            return DateInterval(start: now, end: now)
        }

        return DateInterval(start: startDate, end: endDate)
    }

    func getLastMonthPeriod() -> DateInterval {
        let calendar = Calendar.current
        let now = Date()

        guard let lastMonthDate = calendar.date(byAdding: .month, value: -1, to: now) else {
            return DateInterval(start: now, end: now)
        }

        let components = calendar.dateComponents([.year, .month], from: lastMonthDate)

        guard let startDate = calendar.date(from: components),
              let endDate = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startDate) else {
            return DateInterval(start: now, end: now)
        }

        return DateInterval(start: startDate, end: endDate)
    }

    func getCurrentYearPeriod() -> DateInterval {
        let calendar = Calendar.current
        let now = Date()
        let year = calendar.component(.year, from: now)

        guard let startDate = calendar.date(from: DateComponents(year: year, month: 1, day: 1)),
              let endDate = calendar.date(from: DateComponents(year: year, month: 12, day: 31)) else {
            return DateInterval(start: now, end: now)
        }

        return DateInterval(start: startDate, end: endDate)
    }
}

// MARK: - Data Models

struct FinancialSummary {
    let period: DateInterval
    let totalIncome: Decimal
    let totalExpense: Decimal
    let balance: Decimal
    let transactionCount: Int
    let categoryBreakdown: [CategoryBreakdown]
    let paymentModeBreakdown: [PaymentModeBreakdown]
}

struct CategoryBreakdown: Identifiable {
    let id = UUID()
    let category: String
    let amount: Decimal
    let percentage: Double
    let transactionCount: Int
}

struct PaymentModeBreakdown: Identifiable {
    let id = UUID()
    let paymentMode: PaymentMode
    let amount: Decimal
    let percentage: Double
}

struct MonthlyTrend: Identifiable {
    let id = UUID()
    let month: Date
    let income: Decimal
    let expense: Decimal
    let balance: Decimal
}
