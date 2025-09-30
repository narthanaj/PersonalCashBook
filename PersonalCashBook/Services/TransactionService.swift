//
//  TransactionService.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

enum TransactionError: LocalizedError {
    case notAuthenticated
    case invalidData
    case firestoreError(String)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be signed in to perform this action"
        case .invalidData:
            return "Invalid transaction data"
        case .firestoreError(let message):
            return "Database error: \(message)"
        case .unknown(let message):
            return message
        }
    }
}

@MainActor
class TransactionService: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?

    // MARK: - Real-time Listener

    func startListening() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("No authenticated user")
            return
        }

        isLoading = true

        listener = db.collection("transactions")
            .whereField("userId", isEqualTo: userId)
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    print("Error listening to transactions: \(error.localizedDescription)")
                    self.isLoading = false
                    return
                }

                guard let documents = snapshot?.documents else {
                    self.isLoading = false
                    return
                }

                self.transactions = documents.compactMap { document in
                    try? document.data(as: Transaction.self)
                }

                self.isLoading = false
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - CRUD Operations

    func createTransaction(_ transaction: Transaction) async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw TransactionError.notAuthenticated
        }

        var newTransaction = transaction
        newTransaction.userId = userId
        newTransaction.createdAt = Date()
        newTransaction.updatedAt = Date()

        do {
            let _ = try db.collection("transactions").addDocument(from: newTransaction)
        } catch {
            throw TransactionError.firestoreError(error.localizedDescription)
        }
    }

    func updateTransaction(_ transaction: Transaction) async throws {
        guard Auth.auth().currentUser?.uid != nil else {
            throw TransactionError.notAuthenticated
        }

        guard let transactionId = transaction.id else {
            throw TransactionError.invalidData
        }

        var updatedTransaction = transaction
        updatedTransaction.updatedAt = Date()

        do {
            try db.collection("transactions").document(transactionId).setData(from: updatedTransaction)
        } catch {
            throw TransactionError.firestoreError(error.localizedDescription)
        }
    }

    func deleteTransaction(_ transaction: Transaction) async throws {
        guard Auth.auth().currentUser?.uid != nil else {
            throw TransactionError.notAuthenticated
        }

        guard let transactionId = transaction.id else {
            throw TransactionError.invalidData
        }

        do {
            try await db.collection("transactions").document(transactionId).delete()
        } catch {
            throw TransactionError.firestoreError(error.localizedDescription)
        }
    }

    func getTransaction(id: String) async throws -> Transaction {
        guard Auth.auth().currentUser?.uid != nil else {
            throw TransactionError.notAuthenticated
        }

        do {
            let document = try await db.collection("transactions").document(id).getDocument()
            guard let transaction = try? document.data(as: Transaction.self) else {
                throw TransactionError.invalidData
            }
            return transaction
        } catch {
            throw TransactionError.firestoreError(error.localizedDescription)
        }
    }

    // MARK: - Filtering & Search

    func filterTransactions(
        by type: TransactionType? = nil,
        category: String? = nil,
        startDate: Date? = nil,
        endDate: Date? = nil
    ) -> [Transaction] {
        var filtered = transactions

        if let type = type {
            filtered = filtered.filter { $0.type == type }
        }

        if let category = category {
            filtered = filtered.filter { $0.category == category }
        }

        if let startDate = startDate {
            filtered = filtered.filter { $0.date >= startDate }
        }

        if let endDate = endDate {
            filtered = filtered.filter { $0.date <= endDate }
        }

        return filtered
    }

    func searchTransactions(query: String) -> [Transaction] {
        guard !query.isEmpty else { return transactions }

        let lowercasedQuery = query.lowercased()
        return transactions.filter { transaction in
            transaction.category.lowercased().contains(lowercasedQuery) ||
            transaction.note?.lowercased().contains(lowercasedQuery) == true ||
            String(describing: transaction.amount).contains(lowercasedQuery)
        }
    }

    // MARK: - Statistics

    func getTotalIncome(for period: DateInterval? = nil) -> Decimal {
        let filtered = filterByPeriod(transactions, period: period)
        return filtered
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
    }

    func getTotalExpense(for period: DateInterval? = nil) -> Decimal {
        let filtered = filterByPeriod(transactions, period: period)
        return filtered
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
    }

    func getBalance(for period: DateInterval? = nil) -> Decimal {
        getTotalIncome(for: period) - getTotalExpense(for: period)
    }

    func getCategoryTotals(for type: TransactionType, period: DateInterval? = nil) -> [String: Decimal] {
        let filtered = filterByPeriod(transactions, period: period)
            .filter { $0.type == type }

        var categoryTotals: [String: Decimal] = [:]
        for transaction in filtered {
            categoryTotals[transaction.category, default: 0] += transaction.amount
        }

        return categoryTotals
    }

    private func filterByPeriod(_ transactions: [Transaction], period: DateInterval?) -> [Transaction] {
        guard let period = period else { return transactions }
        return transactions.filter { period.contains($0.date) }
    }

    deinit {
        listener?.remove()
    }
}
