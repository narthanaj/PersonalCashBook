//
//  BudgetViewModel.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class BudgetViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var budgetProgress: [BudgetProgress] = []
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showError = false
    @Published var showCreateBudget = false

    // Create/Edit budget properties
    @Published var amount: String = ""
    @Published var selectedCategory: Category?
    @Published var selectedPeriod: BudgetPeriod = .monthly
    @Published var startDate: Date = Date()
    @Published var alertThreshold: Double = 0.8
    @Published var showCategoryPicker = false

    private let budgetService = BudgetService()
    private let transactionService = TransactionService()
    private var cancellables = Set<AnyCancellable>()
    private var budgetToEdit: Budget?

    var isEditMode: Bool {
        budgetToEdit != nil
    }

    var isFormValid: Bool {
        guard !amount.isEmpty,
              let amountValue = Decimal(string: amount),
              amountValue > 0,
              selectedCategory != nil else {
            return false
        }
        return true
    }

    var endDate: Date {
        switch selectedPeriod {
        case .monthly:
            return Calendar.current.date(byAdding: .month, value: 1, to: startDate) ?? startDate
        case .yearly:
            return Calendar.current.date(byAdding: .year, value: 1, to: startDate) ?? startDate
        }
    }

    init() {
        setupBindings()
        startListening()
    }

    private func setupBindings() {
        // Observe budgets
        budgetService.$budgets
            .receive(on: DispatchQueue.main)
            .sink { [weak self] budgets in
                self?.budgets = budgets
                self?.updateBudgetProgress()
            }
            .store(in: &cancellables)

        budgetService.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: &$isLoading)

        // Observe transactions
        transactionService.$transactions
            .receive(on: DispatchQueue.main)
            .sink { [weak self] transactions in
                self?.transactions = transactions
                self?.updateBudgetProgress()
            }
            .store(in: &cancellables)
    }

    func startListening() {
        budgetService.startListening()
        transactionService.startListening()
    }

    private func updateBudgetProgress() {
        budgetProgress = budgetService.calculateAllBudgetProgress(transactions: transactions)
    }

    // MARK: - Create/Update Budget

    func initForEditing(_ budget: Budget) {
        budgetToEdit = budget
        amount = String(describing: budget.amount)
        selectedCategory = Category.predefinedCategories.first { $0.name == budget.category }
        selectedPeriod = budget.period
        startDate = budget.startDate
        alertThreshold = budget.alertThreshold
    }

    func saveBudget() async -> Bool {
        guard isFormValid else {
            errorMessage = "Please fill in all required fields"
            showError = true
            return false
        }

        guard let amountValue = Decimal(string: amount),
              let category = selectedCategory else {
            errorMessage = "Invalid budget data"
            showError = true
            return false
        }

        isLoading = true

        do {
            let budget: Budget
            if let existingBudget = budgetToEdit {
                // Update existing budget
                budget = Budget(
                    id: existingBudget.id,
                    userId: existingBudget.userId,
                    category: category.name,
                    amount: amountValue,
                    period: selectedPeriod,
                    startDate: startDate,
                    endDate: endDate,
                    alertThreshold: alertThreshold
                )
                try await budgetService.updateBudget(budget)
            } else {
                // Create new budget
                budget = Budget(
                    userId: "",
                    category: category.name,
                    amount: amountValue,
                    period: selectedPeriod,
                    startDate: startDate,
                    endDate: endDate,
                    alertThreshold: alertThreshold
                )
                try await budgetService.createBudget(budget)
            }

            clearForm()
            isLoading = false
            return true

        } catch let error as BudgetError {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        } catch {
            errorMessage = "Failed to save budget"
            showError = true
            isLoading = false
            return false
        }
    }

    // MARK: - Delete Budget

    func deleteBudget(_ budget: Budget) async {
        do {
            try await budgetService.deleteBudget(budget)
        } catch let error as BudgetError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "Failed to delete budget"
            showError = true
        }
    }

    // MARK: - Helper Methods

    func selectCategory(_ category: Category) {
        selectedCategory = category
        showCategoryPicker = false
    }

    func clearForm() {
        amount = ""
        selectedCategory = nil
        selectedPeriod = .monthly
        startDate = Date()
        alertThreshold = 0.8
        budgetToEdit = nil
    }

    func formattedAmount(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }

    func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    func formattedPercentage(_ percentage: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: percentage)) ?? "0%"
    }

    // MARK: - Budget Analysis

    var activeBudgets: [BudgetProgress] {
        let now = Date()
        return budgetProgress.filter { progress in
            progress.budget.startDate <= now && progress.budget.endDate >= now
        }
    }

    var budgetsNeedingAlert: [BudgetProgress] {
        return budgetProgress.filter { $0.status == .warning || $0.status == .exceeded }
    }

    var totalBudgetAmount: Decimal {
        activeBudgets.reduce(Decimal.zero) { $0 + $1.budget.amount }
    }

    var totalSpent: Decimal {
        activeBudgets.reduce(Decimal.zero) { $0 + $1.spent }
    }

    var totalRemaining: Decimal {
        activeBudgets.reduce(Decimal.zero) { $0 + $1.remaining }
    }

    var overallProgress: Double {
        let total = Double(truncating: totalBudgetAmount as NSDecimalNumber)
        let spent = Double(truncating: totalSpent as NSDecimalNumber)
        return total > 0 ? spent / total : 0
    }
}
