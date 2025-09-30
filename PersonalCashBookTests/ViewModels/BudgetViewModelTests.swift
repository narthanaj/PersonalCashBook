//
//  BudgetViewModelTests.swift
//  PersonalCashBookTests
//
//  Created on 2025-10-01.
//

import XCTest
@testable import PersonalCashBook

@MainActor
final class BudgetViewModelTests: XCTestCase {

    var viewModel: BudgetViewModel!

    override func setUp() {
        super.setUp()
        viewModel = BudgetViewModel()
    }

    override func tearDown() {
        viewModel = nil
        super.tearDown()
    }

    // MARK: - Form Validation Tests

    func testFormValidation_WithValidData_ReturnsTrue() {
        // Given
        viewModel.amount = "100.50"
        viewModel.selectedCategory = Category.predefinedCategories.first
        viewModel.selectedPeriod = .monthly

        // When
        let isValid = viewModel.isFormValid

        // Then
        XCTAssertTrue(isValid, "Form should be valid with all required fields filled")
    }

    func testFormValidation_WithEmptyAmount_ReturnsFalse() {
        // Given
        viewModel.amount = ""
        viewModel.selectedCategory = Category.predefinedCategories.first
        viewModel.selectedPeriod = .monthly

        // When
        let isValid = viewModel.isFormValid

        // Then
        XCTAssertFalse(isValid, "Form should be invalid with empty amount")
    }

    func testFormValidation_WithZeroAmount_ReturnsFalse() {
        // Given
        viewModel.amount = "0"
        viewModel.selectedCategory = Category.predefinedCategories.first
        viewModel.selectedPeriod = .monthly

        // When
        let isValid = viewModel.isFormValid

        // Then
        XCTAssertFalse(isValid, "Form should be invalid with zero amount")
    }

    func testFormValidation_WithNegativeAmount_ReturnsFalse() {
        // Given
        viewModel.amount = "-50"
        viewModel.selectedCategory = Category.predefinedCategories.first
        viewModel.selectedPeriod = .monthly

        // When
        let isValid = viewModel.isFormValid

        // Then
        XCTAssertFalse(isValid, "Form should be invalid with negative amount")
    }

    func testFormValidation_WithoutCategory_ReturnsFalse() {
        // Given
        viewModel.amount = "100"
        viewModel.selectedCategory = nil
        viewModel.selectedPeriod = .monthly

        // When
        let isValid = viewModel.isFormValid

        // Then
        XCTAssertFalse(isValid, "Form should be invalid without selected category")
    }

    // MARK: - End Date Calculation Tests

    func testEndDate_WithMonthlyPeriod_ReturnsOneMonthLater() {
        // Given
        let startDate = Date()
        viewModel.startDate = startDate
        viewModel.selectedPeriod = .monthly

        // When
        let endDate = viewModel.endDate

        // Then
        let calendar = Calendar.current
        let expectedEndDate = calendar.date(byAdding: .month, value: 1, to: startDate)

        XCTAssertNotNil(expectedEndDate)
        XCTAssertEqual(calendar.compare(endDate, to: expectedEndDate!, toGranularity: .day), .orderedSame)
    }

    func testEndDate_WithYearlyPeriod_ReturnsOneYearLater() {
        // Given
        let startDate = Date()
        viewModel.startDate = startDate
        viewModel.selectedPeriod = .yearly

        // When
        let endDate = viewModel.endDate

        // Then
        let calendar = Calendar.current
        let expectedEndDate = calendar.date(byAdding: .year, value: 1, to: startDate)

        XCTAssertNotNil(expectedEndDate)
        XCTAssertEqual(calendar.compare(endDate, to: expectedEndDate!, toGranularity: .day), .orderedSame)
    }

    // MARK: - Budget Analysis Tests

    func testActiveBudgets_FiltersCurrentBudgets() {
        // Given
        let now = Date()
        let activeBudget = Budget(
            userId: "test",
            category: "Food",
            amount: 500,
            period: .monthly,
            startDate: Calendar.current.date(byAdding: .day, value: -5, to: now)!,
            endDate: Calendar.current.date(byAdding: .day, value: 25, to: now)!,
            alertThreshold: 0.8
        )

        let progress = BudgetProgress(
            budget: activeBudget,
            spent: 200,
            remaining: 300,
            percentage: 0.4,
            status: .onTrack
        )

        viewModel.budgetProgress = [progress]

        // When
        let activeBudgets = viewModel.activeBudgets

        // Then
        XCTAssertEqual(activeBudgets.count, 1)
    }

    func testBudgetsNeedingAlert_FiltersWarningAndExceeded() {
        // Given
        let now = Date()

        let warningBudget = Budget(
            userId: "test",
            category: "Food",
            amount: 500,
            period: .monthly,
            startDate: now,
            endDate: Calendar.current.date(byAdding: .month, value: 1, to: now)!,
            alertThreshold: 0.8
        )

        let exceededBudget = Budget(
            userId: "test",
            category: "Shopping",
            amount: 300,
            period: .monthly,
            startDate: now,
            endDate: Calendar.current.date(byAdding: .month, value: 1, to: now)!,
            alertThreshold: 0.8
        )

        let onTrackBudget = Budget(
            userId: "test",
            category: "Transport",
            amount: 200,
            period: .monthly,
            startDate: now,
            endDate: Calendar.current.date(byAdding: .month, value: 1, to: now)!,
            alertThreshold: 0.8
        )

        viewModel.budgetProgress = [
            BudgetProgress(budget: warningBudget, spent: 420, remaining: 80, percentage: 0.84, status: .warning),
            BudgetProgress(budget: exceededBudget, spent: 350, remaining: -50, percentage: 1.16, status: .exceeded),
            BudgetProgress(budget: onTrackBudget, spent: 100, remaining: 100, percentage: 0.5, status: .onTrack)
        ]

        // When
        let alertBudgets = viewModel.budgetsNeedingAlert

        // Then
        XCTAssertEqual(alertBudgets.count, 2)
        XCTAssertTrue(alertBudgets.contains { $0.status == .warning })
        XCTAssertTrue(alertBudgets.contains { $0.status == .exceeded })
    }

    // MARK: - Formatting Tests

    func testFormattedAmount_WithDecimal_ReturnsFormattedCurrency() {
        // Given
        let amount: Decimal = 1234.56

        // When
        let formatted = viewModel.formattedAmount(amount)

        // Then
        XCTAssertTrue(formatted.contains("1,234.56") || formatted.contains("1234.56"))
        XCTAssertTrue(formatted.contains("$"))
    }

    func testFormattedPercentage_WithDouble_ReturnsFormattedPercent() {
        // Given
        let percentage: Double = 0.75

        // When
        let formatted = viewModel.formattedPercentage(percentage)

        // Then
        XCTAssertEqual(formatted, "75%")
    }

    // MARK: - Clear Form Tests

    func testClearForm_ResetsAllProperties() {
        // Given
        viewModel.amount = "100"
        viewModel.selectedCategory = Category.predefinedCategories.first
        viewModel.selectedPeriod = .yearly
        viewModel.alertThreshold = 0.9

        // When
        viewModel.clearForm()

        // Then
        XCTAssertEqual(viewModel.amount, "")
        XCTAssertNil(viewModel.selectedCategory)
        XCTAssertEqual(viewModel.selectedPeriod, .monthly)
        XCTAssertEqual(viewModel.alertThreshold, 0.8)
    }
}
