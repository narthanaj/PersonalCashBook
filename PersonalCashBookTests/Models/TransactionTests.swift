//
//  TransactionTests.swift
//  PersonalCashBookTests
//
//  Created on 2025-10-01.
//

import XCTest
@testable import PersonalCashBook

final class TransactionTests: XCTestCase {

    // MARK: - Initialization Tests

    func testTransactionInitialization_WithAllParameters_CreatesTransaction() {
        // Given
        let userId = "test123"
        let type = TransactionType.expense
        let amount: Decimal = 100.50
        let category = "Food & Dining"
        let paymentMode = PaymentMode.cash
        let date = Date()
        let note = "Lunch"

        // When
        let transaction = Transaction(
            userId: userId,
            type: type,
            amount: amount,
            category: category,
            paymentMode: paymentMode,
            date: date,
            note: note
        )

        // Then
        XCTAssertEqual(transaction.userId, userId)
        XCTAssertEqual(transaction.type, type)
        XCTAssertEqual(transaction.amount, amount)
        XCTAssertEqual(transaction.category, category)
        XCTAssertEqual(transaction.paymentMode, paymentMode)
        XCTAssertEqual(transaction.date, date)
        XCTAssertEqual(transaction.note, note)
        XCTAssertNotNil(transaction.createdAt)
        XCTAssertNotNil(transaction.updatedAt)
    }

    func testTransactionInitialization_WithoutOptionalParameters_CreatesTransaction() {
        // Given
        let userId = "test123"
        let type = TransactionType.income
        let amount: Decimal = 1000
        let category = "Salary"
        let paymentMode = PaymentMode.bankTransfer

        // When
        let transaction = Transaction(
            userId: userId,
            type: type,
            amount: amount,
            category: category,
            paymentMode: paymentMode
        )

        // Then
        XCTAssertEqual(transaction.userId, userId)
        XCTAssertEqual(transaction.type, type)
        XCTAssertEqual(transaction.amount, amount)
        XCTAssertNil(transaction.note)
        XCTAssertNil(transaction.receiptImageURL)
    }

    // MARK: - Transaction Type Tests

    func testTransactionType_Income_HasCorrectRawValue() {
        // Given
        let type = TransactionType.income

        // Then
        XCTAssertEqual(type.rawValue, "Income")
    }

    func testTransactionType_Expense_HasCorrectRawValue() {
        // Given
        let type = TransactionType.expense

        // Then
        XCTAssertEqual(type.rawValue, "Expense")
    }

    // MARK: - Payment Mode Tests

    func testPaymentMode_AllCases_HaveCorrectRawValues() {
        // Then
        XCTAssertEqual(PaymentMode.cash.rawValue, "Cash")
        XCTAssertEqual(PaymentMode.card.rawValue, "Card")
        XCTAssertEqual(PaymentMode.bankTransfer.rawValue, "Bank Transfer")
        XCTAssertEqual(PaymentMode.digitalWallet.rawValue, "Digital Wallet")
        XCTAssertEqual(PaymentMode.other.rawValue, "Other")
    }

    func testPaymentMode_AllCases_AreEnumerated() {
        // Given
        let allCases = PaymentMode.allCases

        // Then
        XCTAssertEqual(allCases.count, 5)
        XCTAssertTrue(allCases.contains(.cash))
        XCTAssertTrue(allCases.contains(.card))
        XCTAssertTrue(allCases.contains(.bankTransfer))
        XCTAssertTrue(allCases.contains(.digitalWallet))
        XCTAssertTrue(allCases.contains(.other))
    }

    // MARK: - Codable Tests

    func testTransaction_Encoding_Succeeds() throws {
        // Given
        let transaction = Transaction(
            userId: "test",
            type: .expense,
            amount: 50.75,
            category: "Transport",
            paymentMode: .cash,
            note: "Taxi"
        )

        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(transaction)

        // Then
        XCTAssertGreaterThan(data.count, 0)
    }

    func testTransaction_Decoding_Succeeds() throws {
        // Given
        let transaction = Transaction(
            userId: "test",
            type: .income,
            amount: 1500,
            category: "Salary",
            paymentMode: .bankTransfer,
            note: "Monthly salary"
        )

        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(transaction)

        let decoder = JSONDecoder()
        let decodedTransaction = try decoder.decode(Transaction.self, from: data)

        // Then
        XCTAssertEqual(decodedTransaction.userId, transaction.userId)
        XCTAssertEqual(decodedTransaction.type, transaction.type)
        XCTAssertEqual(decodedTransaction.amount, transaction.amount)
        XCTAssertEqual(decodedTransaction.category, transaction.category)
        XCTAssertEqual(decodedTransaction.paymentMode, transaction.paymentMode)
        XCTAssertEqual(decodedTransaction.note, transaction.note)
    }

    // MARK: - Edge Cases

    func testTransaction_WithZeroAmount_CreatesTransaction() {
        // Given
        let amount: Decimal = 0

        // When
        let transaction = Transaction(
            userId: "test",
            type: .expense,
            amount: amount,
            category: "Test",
            paymentMode: .cash
        )

        // Then
        XCTAssertEqual(transaction.amount, 0)
    }

    func testTransaction_WithVeryLargeAmount_CreatesTransaction() {
        // Given
        let amount: Decimal = 999999999.99

        // When
        let transaction = Transaction(
            userId: "test",
            type: .income,
            amount: amount,
            category: "Test",
            paymentMode: .bankTransfer
        )

        // Then
        XCTAssertEqual(transaction.amount, amount)
    }

    func testTransaction_WithReceiptURL_StoresURL() {
        // Given
        let receiptURL = "https://example.com/receipt.jpg"

        // When
        let transaction = Transaction(
            userId: "test",
            type: .expense,
            amount: 25.50,
            category: "Food",
            paymentMode: .card,
            receiptImageURL: receiptURL
        )

        // Then
        XCTAssertEqual(transaction.receiptImageURL, receiptURL)
    }
}
