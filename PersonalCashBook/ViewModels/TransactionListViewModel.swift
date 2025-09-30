//
//  TransactionListViewModel.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class TransactionListViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var filteredTransactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showError = false
    @Published var searchText = ""

    // Filter options
    @Published var selectedType: TransactionType?
    @Published var selectedCategory: String?
    @Published var startDate: Date?
    @Published var endDate: Date?
    @Published var showFilterSheet = false

    private let transactionService = TransactionService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        setupBindings()
        startListening()
    }

    private func setupBindings() {
        // Observe transaction service
        transactionService.$transactions
            .receive(on: DispatchQueue.main)
            .sink { [weak self] transactions in
                self?.transactions = transactions
                self?.applyFilters()
            }
            .store(in: &cancellables)

        transactionService.$isLoading
            .receive(on: DispatchQueue.main)
            .assign(to: &$isLoading)

        // Observe search text changes
        $searchText
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)

        // Observe filter changes
        Publishers.CombineLatest4($selectedType, $selectedCategory, $startDate, $endDate)
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { [weak self] _, _, _, _ in
                self?.applyFilters()
            }
            .store(in: &cancellables)
    }

    func startListening() {
        transactionService.startListening()
    }

    func stopListening() {
        transactionService.stopListening()
    }

    // MARK: - Filtering & Search

    func applyFilters() {
        var filtered = transactions

        // Apply type filter
        if let type = selectedType {
            filtered = filtered.filter { $0.type == type }
        }

        // Apply category filter
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        // Apply date filters
        if let startDate = startDate {
            filtered = filtered.filter { $0.date >= startDate }
        }

        if let endDate = endDate {
            filtered = filtered.filter { $0.date <= endDate }
        }

        // Apply search
        if !searchText.isEmpty {
            let lowercasedQuery = searchText.lowercased()
            filtered = filtered.filter { transaction in
                transaction.category.lowercased().contains(lowercasedQuery) ||
                transaction.note?.lowercased().contains(lowercasedQuery) == true ||
                String(describing: transaction.amount).contains(lowercasedQuery)
            }
        }

        filteredTransactions = filtered
    }

    func clearFilters() {
        selectedType = nil
        selectedCategory = nil
        startDate = nil
        endDate = nil
        searchText = ""
    }

    var hasActiveFilters: Bool {
        selectedType != nil || selectedCategory != nil || startDate != nil || endDate != nil || !searchText.isEmpty
    }

    // MARK: - Delete Transaction

    func deleteTransaction(_ transaction: Transaction) async {
        do {
            try await transactionService.deleteTransaction(transaction)
        } catch let error as TransactionError {
            errorMessage = error.localizedDescription
            showError = true
        } catch {
            errorMessage = "Failed to delete transaction"
            showError = true
        }
    }

    // MARK: - Statistics

    var totalIncome: Decimal {
        filteredTransactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    var totalExpense: Decimal {
        filteredTransactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    var balance: Decimal {
        totalIncome - totalExpense
    }

    // MARK: - Grouping

    func groupedTransactions() -> [Date: [Transaction]] {
        Dictionary(grouping: filteredTransactions) { transaction in
            Calendar.current.startOfDay(for: transaction.date)
        }
    }

    func sortedDates() -> [Date] {
        Array(groupedTransactions().keys).sorted(by: >)
    }

    // MARK: - Formatting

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

    func relativeDateString(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d, yyyy"
            return formatter.string(from: date)
        }
    }
}
