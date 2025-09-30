//
//  CreateBudgetView.swift
//  PersonalCashBook
//
//  Created on 2025-10-01.
//

import SwiftUI

struct CreateBudgetView: View {
    @ObservedObject var viewModel: BudgetViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                amountSection
                categorySection
                periodSection
                dateSection
                alertThresholdSection
            }
            .navigationTitle(viewModel.isEditMode ? "Edit Budget" : "Create Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        viewModel.clearForm()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(viewModel.isEditMode ? "Save" : "Create") {
                        Task {
                            if await viewModel.saveBudget() {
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

    // MARK: - Amount Section

    private var amountSection: some View {
        Section {
            HStack {
                Text("$")
                    .font(.title2)
                    .foregroundColor(.secondary)

                TextField("0.00", text: $viewModel.amount)
                    .font(.title2)
                    .keyboardType(.decimalPad)
            }
        } header: {
            Text("Budget Amount")
        } footer: {
            Text("Set the maximum amount you want to spend in this category")
        }
    }

    // MARK: - Category Section

    private var categorySection: some View {
        Section {
            Button(action: {
                viewModel.showCategoryPicker = true
            }) {
                HStack {
                    Text("Category")
                        .foregroundColor(.primary)

                    Spacer()

                    if let category = viewModel.selectedCategory {
                        HStack(spacing: 8) {
                            Image(systemName: category.icon)
                                .foregroundColor(Color(hex: category.color))
                            Text(category.name)
                                .foregroundColor(.secondary)
                        }
                    } else {
                        Text("Select Category")
                            .foregroundColor(.secondary)
                    }

                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                        .font(.caption)
                }
            }
        } footer: {
            Text("Choose the category you want to set a budget for")
        }
    }

    // MARK: - Period Section

    private var periodSection: some View {
        Section {
            Picker("Budget Period", selection: $viewModel.selectedPeriod) {
                ForEach(BudgetPeriod.allCases, id: \.self) { period in
                    Text(period.rawValue).tag(period)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Text("Budget Period")
        } footer: {
            Text("The time period for this budget")
        }
    }

    // MARK: - Date Section

    private var dateSection: some View {
        Section {
            DatePicker(
                "Start Date",
                selection: $viewModel.startDate,
                displayedComponents: [.date]
            )

            HStack {
                Text("End Date")
                    .foregroundColor(.primary)
                Spacer()
                Text(viewModel.formattedDate(viewModel.endDate))
                    .foregroundColor(.secondary)
            }
        } footer: {
            Text("End date is automatically calculated based on the selected period")
        }
    }

    // MARK: - Alert Threshold Section

    private var alertThresholdSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Alert at")
                    Spacer()
                    Text(viewModel.formattedPercentage(viewModel.alertThreshold))
                        .foregroundColor(.blue)
                        .fontWeight(.semibold)
                }

                Slider(value: $viewModel.alertThreshold, in: 0.5...0.95, step: 0.05)
                    .accentColor(.blue)
            }
        } header: {
            Text("Alert Threshold")
        } footer: {
            Text("You'll receive a warning when spending reaches this percentage of your budget")
        }
    }
}

#Preview {
    CreateBudgetView(viewModel: BudgetViewModel())
}
