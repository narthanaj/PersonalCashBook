//
//  ReportServiceTests.swift
//  PersonalCashBookTests
//
//  Created on 2025-10-01.
//

import XCTest
@testable import PersonalCashBook

@MainActor
final class ReportServiceTests: XCTestCase {

    var reportService: ReportService!

    override func setUp() {
        super.setUp()
        reportService = ReportService()
    }

    override func tearDown() {
        reportService = nil
        super.tearDown()
    }

    // MARK: - Test Data

    func createSampleTransactions() -> [Transaction] {
        let now = Date()
        return [
            Transaction(
                userId: "test",
                type: .income,
                amount: 1000,
                category: "Salary",
                paymentMode: .bankTransfer,
                date: now
            ),
            Transaction(
                userId: "test",
                type: .expense,
                amount: 200,
                category: "Food & Dining",
                paymentMode: .cash,
                date: now
            ),
            Transaction(
                userId: "test",
                type: .expense,
                amount: 150,
                category: "Shopping",
                paymentMode: .card,
                date: now
            ),
            Transaction(
                userId: "test",
                type: .expense,
                amount: 100,
                category: "Food & Dining",
                paymentMode: .cash,
                date: now
            )
        ]
    }

    // MARK: - Summary Generation Tests

    func testGenerateSummary_WithTransactions_CalculatesCorrectTotals() {
        // Given
        let transactions = createSampleTransactions()
        let period = reportService.getCurrentMonthPeriod()

        // When
        let summary = reportService.generateSummary(transactions: transactions, period: period)

        // Then
        XCTAssertEqual(summary.totalIncome, 1000)
        XCTAssertEqual(summary.totalExpense, 450)
        XCTAssertEqual(summary.balance, 550)
        XCTAssertEqual(summary.transactionCount, 4)
    }

    func testGenerateSummary_WithEmptyTransactions_ReturnsZeroValues() {
        // Given
        let transactions: [Transaction] = []
        let period = reportService.getCurrentMonthPeriod()

        // When
        let summary = reportService.generateSummary(transactions: transactions, period: period)

        // Then
        XCTAssertEqual(summary.totalIncome, 0)
        XCTAssertEqual(summary.totalExpense, 0)
        XCTAssertEqual(summary.balance, 0)
        XCTAssertEqual(summary.transactionCount, 0)
    }

    // MARK: - Category Breakdown Tests

    func testCalculateCategoryBreakdown_GroupsByCategory() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let breakdown = reportService.calculateCategoryBreakdown(transactions: transactions)

        // Then
        XCTAssertEqual(breakdown.count, 2) // Food & Shopping
        XCTAssertTrue(breakdown.contains { $0.category == "Food & Dining" })
        XCTAssertTrue(breakdown.contains { $0.category == "Shopping" })
    }

    func testCalculateCategoryBreakdown_CalculatesCorrectAmounts() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let breakdown = reportService.calculateCategoryBreakdown(transactions: transactions)

        // Then
        let foodBreakdown = breakdown.first { $0.category == "Food & Dining" }
        XCTAssertEqual(foodBreakdown?.amount, 300) // 200 + 100
        XCTAssertEqual(foodBreakdown?.transactionCount, 2)

        let shoppingBreakdown = breakdown.first { $0.category == "Shopping" }
        XCTAssertEqual(shoppingBreakdown?.amount, 150)
        XCTAssertEqual(shoppingBreakdown?.transactionCount, 1)
    }

    func testCalculateCategoryBreakdown_CalculatesCorrectPercentages() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let breakdown = reportService.calculateCategoryBreakdown(transactions: transactions)

        // Then
        let foodBreakdown = breakdown.first { $0.category == "Food & Dining" }
        XCTAssertEqual(foodBreakdown?.percentage, 300.0 / 450.0, accuracy: 0.01)

        let shoppingBreakdown = breakdown.first { $0.category == "Shopping" }
        XCTAssertEqual(shoppingBreakdown?.percentage, 150.0 / 450.0, accuracy: 0.01)
    }

    func testCalculateCategoryBreakdown_SortsByAmountDescending() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let breakdown = reportService.calculateCategoryBreakdown(transactions: transactions)

        // Then
        XCTAssertEqual(breakdown[0].category, "Food & Dining") // Higher amount first
        XCTAssertEqual(breakdown[1].category, "Shopping")
    }

    // MARK: - Payment Mode Breakdown Tests

    func testCalculatePaymentModeBreakdown_GroupsByPaymentMode() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let breakdown = reportService.calculatePaymentModeBreakdown(transactions: transactions)

        // Then
        XCTAssertGreaterThan(breakdown.count, 0)
        XCTAssertTrue(breakdown.contains { $0.paymentMode == .cash })
        XCTAssertTrue(breakdown.contains { $0.paymentMode == .card })
        XCTAssertTrue(breakdown.contains { $0.paymentMode == .bankTransfer })
    }

    func testCalculatePaymentModeBreakdown_CalculatesCorrectAmounts() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let breakdown = reportService.calculatePaymentModeBreakdown(transactions: transactions)

        // Then
        let cashBreakdown = breakdown.first { $0.paymentMode == .cash }
        XCTAssertEqual(cashBreakdown?.amount, 300) // 200 + 100

        let cardBreakdown = breakdown.first { $0.paymentMode == .card }
        XCTAssertEqual(cardBreakdown?.amount, 150)

        let transferBreakdown = breakdown.first { $0.paymentMode == .bankTransfer }
        XCTAssertEqual(transferBreakdown?.amount, 1000)
    }

    // MARK: - Period Helper Tests

    func testGetCurrentMonthPeriod_ReturnsValidInterval() {
        // When
        let period = reportService.getCurrentMonthPeriod()

        // Then
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: now)

        XCTAssertNotNil(components.year)
        XCTAssertNotNil(components.month)

        // Verify start date is beginning of month
        let startComponents = calendar.dateComponents([.day], from: period.start)
        XCTAssertEqual(startComponents.day, 1)

        // Verify period duration is approximately one month
        let duration = period.duration
        XCTAssertGreaterThan(duration, 27 * 24 * 60 * 60) // At least 27 days
        XCTAssertLessThan(duration, 32 * 24 * 60 * 60) // At most 32 days
    }

    func testGetLastMonthPeriod_ReturnsValidInterval() {
        // When
        let period = reportService.getLastMonthPeriod()

        // Then
        let now = Date()
        let calendar = Calendar.current

        // Verify period end is before current month
        XCTAssertLessThan(period.end, now)

        // Verify start date is beginning of last month
        let startComponents = calendar.dateComponents([.day], from: period.start)
        XCTAssertEqual(startComponents.day, 1)
    }

    func testGetCurrentYearPeriod_ReturnsValidInterval() {
        // When
        let period = reportService.getCurrentYearPeriod()

        // Then
        let calendar = Calendar.current
        let now = Date()
        let year = calendar.component(.year, from: now)

        let startComponents = calendar.dateComponents([.year, .month, .day], from: period.start)
        XCTAssertEqual(startComponents.year, year)
        XCTAssertEqual(startComponents.month, 1)
        XCTAssertEqual(startComponents.day, 1)

        let endComponents = calendar.dateComponents([.year, .month, .day], from: period.end)
        XCTAssertEqual(endComponents.year, year)
        XCTAssertEqual(endComponents.month, 12)
        XCTAssertEqual(endComponents.day, 31)
    }

    // MARK: - Monthly Trend Tests

    func testCalculateMonthlyTrend_ReturnsCorrectNumberOfMonths() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let trends = reportService.calculateMonthlyTrend(transactions: transactions, months: 6)

        // Then
        XCTAssertEqual(trends.count, 6)
    }

    func testCalculateMonthlyTrend_CalculatesBalanceCorrectly() {
        // Given
        let transactions = createSampleTransactions()

        // When
        let trends = reportService.calculateMonthlyTrend(transactions: transactions, months: 3)

        // Then
        XCTAssertEqual(trends.count, 3)
        // Current month should have all transactions
        let currentMonthTrend = trends.last
        XCTAssertNotNil(currentMonthTrend)
        XCTAssertEqual(currentMonthTrend?.balance, 550) // 1000 - 450
    }
}
