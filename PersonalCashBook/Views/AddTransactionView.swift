//
//  AddTransactionView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI
import PhotosUI

struct AddTransactionView: View {
    @StateObject private var viewModel: AddTransactionViewModel
    @Environment(\.dismiss) var dismiss

    init(transaction: Transaction? = nil) {
        if let transaction = transaction {
            _viewModel = StateObject(wrappedValue: AddTransactionViewModel(transaction: transaction))
        } else {
            _viewModel = StateObject(wrappedValue: AddTransactionViewModel())
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    transactionTypeSection
                    amountSection
                    categorySection
                    paymentModeSection
                    dateSection
                    noteSection
                    receiptSection
                }
                .padding()
            }
            .navigationTitle(viewModel.isEditMode ? "Edit Transaction" : "Add Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(viewModel.isEditMode ? "Save" : "Add") {
                        Task {
                            if await viewModel.saveTransaction() {
                                dismiss()
                            }
                        }
                    }
                    .disabled(!viewModel.isFormValid || viewModel.isLoading)
                }
            }
            .sheet(isPresented: $viewModel.showCategoryPicker) {
                CategoryPickerView(selectedCategory: $viewModel.selectedCategory)
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
            .overlay {
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                }
            }
        }
    }

    // MARK: - Transaction Type Section

    private var transactionTypeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Transaction Type")
                .font(.headline)

            HStack(spacing: 12) {
                TypeButton(
                    type: .income,
                    isSelected: viewModel.selectedType == .income
                ) {
                    viewModel.selectedType = .income
                }

                TypeButton(
                    type: .expense,
                    isSelected: viewModel.selectedType == .expense
                ) {
                    viewModel.selectedType = .expense
                }
            }
        }
    }

    // MARK: - Amount Section

    private var amountSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Amount")
                .font(.headline)

            HStack {
                Text("$")
                    .font(.title2)
                    .foregroundColor(.secondary)

                TextField("0.00", text: $viewModel.amount)
                    .font(.system(size: 32, weight: .bold))
                    .keyboardType(.decimalPad)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }

    // MARK: - Category Section

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Category")
                .font(.headline)

            Button(action: {
                viewModel.showCategoryPicker = true
            }) {
                HStack {
                    if let category = viewModel.selectedCategory {
                        Image(systemName: category.icon)
                            .foregroundColor(Color(hex: category.color))
                        Text(category.name)
                            .foregroundColor(.primary)
                    } else {
                        Text("Select Category")
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }

    // MARK: - Payment Mode Section

    private var paymentModeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Payment Mode")
                .font(.headline)

            Menu {
                ForEach(PaymentMode.allCases, id: \.self) { mode in
                    Button(action: {
                        viewModel.selectedPaymentMode = mode
                    }) {
                        HStack {
                            Text(mode.rawValue)
                            if viewModel.selectedPaymentMode == mode {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(viewModel.selectedPaymentMode.rawValue)
                        .foregroundColor(.primary)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }

    // MARK: - Date Section

    private var dateSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Date")
                .font(.headline)

            DatePicker(
                "",
                selection: $viewModel.date,
                displayedComponents: [.date]
            )
            .datePickerStyle(.compact)
            .labelsHidden()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - Note Section

    private var noteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Note (Optional)")
                .font(.headline)

            TextEditor(text: $viewModel.note)
                .frame(height: 100)
                .padding(8)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
        }
    }

    // MARK: - Receipt Section

    private var receiptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Receipt (Optional)")
                .font(.headline)

            if let image = viewModel.receiptImage {
                VStack(spacing: 12) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .cornerRadius(12)

                    Button(role: .destructive) {
                        viewModel.removeReceiptImage()
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Remove Receipt")
                        }
                        .foregroundColor(.red)
                    }
                }
            } else {
                PhotosPicker(
                    selection: $viewModel.selectedPhotoItem,
                    matching: .images
                ) {
                    HStack {
                        Image(systemName: "camera")
                        Text("Add Receipt Photo")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
        }
    }
}

// MARK: - Type Button Component

struct TypeButton: View {
    let type: TransactionType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: type == .income ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                Text(type.rawValue)
            }
            .font(.headline)
            .foregroundColor(isSelected ? .white : (type == .income ? .green : .red))
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? (type == .income ? Color.green : Color.red) : Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

#Preview {
    AddTransactionView()
}
