//
//  AddTransactionViewModel.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import Foundation
import Combine
import SwiftUI
import PhotosUI

@MainActor
class AddTransactionViewModel: ObservableObject {
    @Published var amount: String = ""
    @Published var selectedType: TransactionType = .expense
    @Published var selectedCategory: Category?
    @Published var selectedPaymentMode: PaymentMode = .cash
    @Published var date: Date = Date()
    @Published var note: String = ""
    @Published var receiptImage: UIImage?
    @Published var selectedPhotoItem: PhotosPickerItem?

    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showError = false
    @Published var showImagePicker = false
    @Published var showCategoryPicker = false

    private let transactionService = TransactionService()
    private let storageService = StorageService()
    private var transactionToEdit: Transaction?
    private var cancellables = Set<AnyCancellable>()

    var isEditMode: Bool {
        transactionToEdit != nil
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

    init() {
        setupPhotoItemObserver()
    }

    // Initialize for editing
    init(transaction: Transaction) {
        self.transactionToEdit = transaction
        self.amount = String(describing: transaction.amount)
        self.selectedType = transaction.type
        self.selectedCategory = Category.predefinedCategories.first { $0.name == transaction.category }
        self.selectedPaymentMode = transaction.paymentMode
        self.date = transaction.date
        self.note = transaction.note ?? ""

        setupPhotoItemObserver()

        // Load receipt image if exists
        if let receiptURL = transaction.receiptImageURL {
            Task {
                await loadReceiptImage(from: receiptURL)
            }
        }
    }

    private func setupPhotoItemObserver() {
        $selectedPhotoItem
            .sink { [weak self] item in
                guard let self = self, let item = item else { return }
                Task {
                    await self.loadImage(from: item)
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Image Handling

    private func loadImage(from item: PhotosPickerItem) async {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else {
            return
        }

        await MainActor.run {
            self.receiptImage = image
        }
    }

    private func loadReceiptImage(from urlString: String) async {
        do {
            let image = try await storageService.downloadReceiptImage(from: urlString)
            await MainActor.run {
                self.receiptImage = image
            }
        } catch {
            print("Failed to load receipt image: \(error.localizedDescription)")
        }
    }

    func removeReceiptImage() {
        receiptImage = nil
        selectedPhotoItem = nil
    }

    // MARK: - Save Transaction

    func saveTransaction() async -> Bool {
        guard isFormValid else {
            errorMessage = "Please fill in all required fields"
            showError = true
            return false
        }

        guard let amountValue = Decimal(string: amount),
              let category = selectedCategory else {
            errorMessage = "Invalid transaction data"
            showError = true
            return false
        }

        isLoading = true

        do {
            var receiptURL: String?

            // Upload receipt image if present
            if let image = receiptImage {
                let tempId = transactionToEdit?.id ?? UUID().uuidString
                receiptURL = try await storageService.uploadReceiptImage(image, transactionId: tempId)
            }

            let transaction: Transaction
            if let existingTransaction = transactionToEdit {
                // Update existing transaction
                transaction = Transaction(
                    id: existingTransaction.id,
                    userId: existingTransaction.userId,
                    type: selectedType,
                    amount: amountValue,
                    category: category.name,
                    paymentMode: selectedPaymentMode,
                    date: date,
                    note: note.isEmpty ? nil : note,
                    receiptImageURL: receiptURL ?? existingTransaction.receiptImageURL
                )
                try await transactionService.updateTransaction(transaction)
            } else {
                // Create new transaction
                transaction = Transaction(
                    userId: "",
                    type: selectedType,
                    amount: amountValue,
                    category: category.name,
                    paymentMode: selectedPaymentMode,
                    date: date,
                    note: note.isEmpty ? nil : note,
                    receiptImageURL: receiptURL
                )
                try await transactionService.createTransaction(transaction)
            }

            isLoading = false
            return true

        } catch let error as TransactionError {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        } catch let error as StorageError {
            errorMessage = error.localizedDescription
            showError = true
            isLoading = false
            return false
        } catch {
            errorMessage = "Failed to save transaction"
            showError = true
            isLoading = false
            return false
        }
    }

    // MARK: - Category Selection

    func selectCategory(_ category: Category) {
        selectedCategory = category
        showCategoryPicker = false
    }

    // MARK: - Helper Methods

    func formattedAmount() -> String {
        guard let amountValue = Decimal(string: amount) else {
            return "$0.00"
        }

        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amountValue as NSDecimalNumber) ?? "$0.00"
    }

    func clearForm() {
        amount = ""
        selectedType = .expense
        selectedCategory = nil
        selectedPaymentMode = .cash
        date = Date()
        note = ""
        receiptImage = nil
        selectedPhotoItem = nil
        transactionToEdit = nil
    }
}
