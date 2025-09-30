//
//  TransactionDetailView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI

struct TransactionDetailView: View {
    let transaction: Transaction
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var receiptImage: UIImage?
    @Environment(\.dismiss) var dismiss

    private let storageService = StorageService()
    private let transactionService = TransactionService()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                detailsSection
                receiptSection
                deleteButton
            }
            .padding()
        }
        .navigationTitle("Transaction Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            AddTransactionView(transaction: transaction)
        }
        .alert("Delete Transaction", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                Task {
                    await deleteTransaction()
                }
            }
        } message: {
            Text("Are you sure you want to delete this transaction? This action cannot be undone.")
        }
        .task {
            await loadReceipt()
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(transaction.type == .income ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                    .frame(width: 80, height: 80)

                Image(systemName: transaction.type == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(transaction.type == .income ? .green : .red)
            }

            Text(formattedAmount(transaction.amount))
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(transaction.type == .income ? .green : .red)

            Text(transaction.type.rawValue)
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    // MARK: - Details Section

    private var detailsSection: some View {
        VStack(spacing: 0) {
            DetailRow(
                icon: "tag.fill",
                title: "Category",
                value: transaction.category,
                iconColor: getCategoryColor()
            )

            Divider()
                .padding(.leading, 52)

            DetailRow(
                icon: "creditcard.fill",
                title: "Payment Mode",
                value: transaction.paymentMode.rawValue,
                iconColor: .blue
            )

            Divider()
                .padding(.leading, 52)

            DetailRow(
                icon: "calendar",
                title: "Date",
                value: formattedDate(transaction.date),
                iconColor: .orange
            )

            Divider()
                .padding(.leading, 52)

            DetailRow(
                icon: "clock.fill",
                title: "Created",
                value: formattedDateTime(transaction.createdAt),
                iconColor: .purple
            )

            if let note = transaction.note, !note.isEmpty {
                Divider()
                    .padding(.leading, 52)

                DetailRow(
                    icon: "note.text",
                    title: "Note",
                    value: note,
                    iconColor: .gray
                )
            }
        }
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    // MARK: - Receipt Section

    private var receiptSection: some View {
        Group {
            if let receiptURL = transaction.receiptImageURL {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Receipt")
                        .font(.headline)

                    if let image = receiptImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(12)
                            .shadow(radius: 4)
                    } else {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .frame(height: 200)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                }
            }
        }
    }

    // MARK: - Delete Button

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteAlert = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete Transaction")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.red)
            .cornerRadius(12)
        }
        .padding(.top, 20)
    }

    // MARK: - Helper Methods

    private func loadReceipt() async {
        guard let receiptURL = transaction.receiptImageURL else { return }

        do {
            let image = try await storageService.downloadReceiptImage(from: receiptURL)
            await MainActor.run {
                self.receiptImage = image
            }
        } catch {
            print("Failed to load receipt: \(error.localizedDescription)")
        }
    }

    private func deleteTransaction() async {
        do {
            try await transactionService.deleteTransaction(transaction)
            await MainActor.run {
                dismiss()
            }
        } catch {
            print("Failed to delete transaction: \(error.localizedDescription)")
        }
    }

    private func formattedAmount(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: date)
    }

    private func formattedDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func getCategoryColor() -> Color {
        if let category = Category.predefinedCategories.first(where: { $0.name == transaction.category }) {
            return Color(hex: category.color)
        }
        return .blue
    }
}

// MARK: - Detail Row Component

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    let iconColor: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(iconColor)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(value)
                    .font(.body)
            }

            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

#Preview {
    NavigationView {
        TransactionDetailView(
            transaction: Transaction(
                userId: "test",
                type: .expense,
                amount: 45.99,
                category: "Food & Dining",
                paymentMode: .card,
                date: Date(),
                note: "Lunch at restaurant"
            )
        )
    }
}
