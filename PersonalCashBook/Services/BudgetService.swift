//
//  BudgetService.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import FirebaseAuth
import FirebaseFirestore

enum BudgetError: LocalizedError {
    case notAuthenticated
    case invalidData
    case firestoreError(String)
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be signed in to perform this action"
        case .invalidData:
            return "Invalid budget data"
        case .firestoreError(let message):
            return "Database error: \(message)"
        case .unknown(let message):
            return message
        }
    }
}

@MainActor
class BudgetService: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var isLoading = false

    private let db = Firestore.firestore()
    private var listener: ListenerRegistration?
    private let transactionService = TransactionService()

    // MARK: - Real-time Listener

    func startListening() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("No authenticated user")
            return
        }

        isLoading = true

        listener = db.collection("budgets")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    print("Error listening to budgets: \(error.localizedDescription)")
                    self.isLoading = false
                    return
                }

                guard let documents = snapshot?.documents else {
                    self.isLoading = false
                    return
                }

                self.budgets = documents.compactMap { document in
                    try? document.data(as: Budget.self)
                }

                self.isLoading = false
            }
    }

    func stopListening() {
        listener?.remove()
        listener = nil
    }

    // MARK: - CRUD Operations

    func createBudget(_ budget: Budget) async throws {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw BudgetError.notAuthenticated
        }

        var newBudget = budget
        newBudget.userId = userId

        do {
            let _ = try db.collection("budgets").addDocument(from: newBudget)
        } catch {
            throw BudgetError.firestoreError(error.localizedDescription)
        }
    }

    func updateBudget(_ budget: Budget) async throws {
        guard Auth.auth().currentUser?.uid != nil else {
            throw BudgetError.notAuthenticated
        }

        guard let budgetId = budget.id else {
            throw BudgetError.invalidData
        }

        do {
            try db.collection("budgets").document(budgetId).setData(from: budget)
        } catch {
            throw BudgetError.firestoreError(error.localizedDescription)
        }
    }

    func deleteBudget(_ budget: Budget) async throws {
        guard Auth.auth().currentUser?.uid != nil else {
            throw BudgetError.notAuthenticated
        }

        guard let budgetId = budget.id else {
            throw BudgetError.invalidData
        }

        do {
            try await db.collection("budgets").document(budgetId).delete()
        } catch {
            throw BudgetError.firestoreError(error.localizedDescription)
        }
    }

    // MARK: - Budget Progress Calculation

    func calculateBudgetProgress(for budget: Budget, transactions: [Transaction]) -> BudgetProgress {
        let period = DateInterval(start: budget.startDate, end: budget.endDate)

        let relevantTransactions = transactions.filter { transaction in
            transaction.type == .expense &&
            transaction.category == budget.category &&
            period.contains(transaction.date)
        }

        let spent = relevantTransactions.reduce(Decimal.zero) { $0 + $1.amount }
        let remaining = budget.amount - spent
        let percentage = budget.amount > 0 ? Double(truncating: spent as NSDecimalNumber) / Double(truncating: budget.amount as NSDecimalNumber) : 0

        let status: BudgetStatus
        if percentage >= 1.0 {
            status = .exceeded
        } else if percentage >= budget.alertThreshold {
            status = .warning
        } else {
            status = .onTrack
        }

        return BudgetProgress(
            budget: budget,
            spent: spent,
            remaining: remaining,
            percentage: percentage,
            status: status
        )
    }

    func calculateAllBudgetProgress(transactions: [Transaction]) -> [BudgetProgress] {
        return budgets.map { budget in
            calculateBudgetProgress(for: budget, transactions: transactions)
        }
    }

    // MARK: - Budget Alerts

    func getBudgetsNeedingAlert(transactions: [Transaction]) -> [BudgetProgress] {
        let allProgress = calculateAllBudgetProgress(transactions: transactions)
        return allProgress.filter { $0.status == .warning || $0.status == .exceeded }
    }

    // MARK: - Helper Methods

    func getActiveBudgets() -> [Budget] {
        let now = Date()
        return budgets.filter { $0.startDate <= now && $0.endDate >= now }
    }

    func getBudgetsForCategory(_ category: String) -> [Budget] {
        return budgets.filter { $0.category == category }
    }

    deinit {
        listener?.remove()
    }
}

// MARK: - Budget Progress Model

struct BudgetProgress: Identifiable {
    var id: String { budget.id ?? UUID().uuidString }
    let budget: Budget
    let spent: Decimal
    let remaining: Decimal
    let percentage: Double
    let status: BudgetStatus
}

enum BudgetStatus {
    case onTrack
    case warning
    case exceeded

    var color: String {
        switch self {
        case .onTrack:
            return "green"
        case .warning:
            return "orange"
        case .exceeded:
            return "red"
        }
    }

    var icon: String {
        switch self {
        case .onTrack:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .exceeded:
            return "xmark.circle.fill"
        }
    }

    var title: String {
        switch self {
        case .onTrack:
            return "On Track"
        case .warning:
            return "Warning"
        case .exceeded:
            return "Over Budget"
        }
    }
}
