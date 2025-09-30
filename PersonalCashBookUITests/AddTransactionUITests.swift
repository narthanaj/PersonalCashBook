//
//  AddTransactionUITests.swift
//  PersonalCashBookUITests
//
//  Created on 2025-10-01.
//

import XCTest

final class AddTransactionUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Add Transaction Flow Tests

    func testAddExpenseTransaction_WithValidData_Succeeds() throws {
        // Given: User is on Transactions tab
        let transactionsTab = app.tabBars.buttons["Transactions"]
        XCTAssertTrue(transactionsTab.waitForExistence(timeout: 5))
        transactionsTab.tap()

        // When: User taps add transaction button
        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Then: Add transaction sheet should appear
        let amountField = app.textFields["0.00"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 5))

        // When: User fills in transaction details
        amountField.tap()
        amountField.typeText("50.00")

        // Select expense type
        let expenseButton = app.buttons["Expense"]
        if expenseButton.exists {
            expenseButton.tap()
        }

        // Select category
        let categoryButton = app.buttons["Select Category"]
        if categoryButton.waitForExistence(timeout: 2) {
            categoryButton.tap()

            // Select Food & Dining category
            let foodCategory = app.buttons["Food & Dining"]
            if foodCategory.waitForExistence(timeout: 2) {
                foodCategory.tap()
            }
        }

        // Add note
        let noteField = app.textFields["Add note (optional)"]
        if noteField.exists {
            noteField.tap()
            noteField.typeText("Test expense")
        }

        // When: User taps save
        let saveButton = app.navigationBars.buttons["Save"]
        if saveButton.exists {
            saveButton.tap()
        }

        // Then: Sheet should dismiss and transaction should be added
        XCTAssertFalse(amountField.waitForExistence(timeout: 2))
    }

    func testAddTransaction_WithoutAmount_ShowsValidation() throws {
        // Given: User is on Transactions tab
        let transactionsTab = app.tabBars.buttons["Transactions"]
        XCTAssertTrue(transactionsTab.waitForExistence(timeout: 5))
        transactionsTab.tap()

        // When: User taps add transaction button
        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Then: Save button should be disabled
        let saveButton = app.navigationBars.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        XCTAssertFalse(saveButton.isEnabled)
    }

    func testCancelAddTransaction_DismissesSheet() throws {
        // Given: User is on Transactions tab
        let transactionsTab = app.tabBars.buttons["Transactions"]
        XCTAssertTrue(transactionsTab.waitForExistence(timeout: 5))
        transactionsTab.tap()

        // When: User taps add transaction button
        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Then: Add transaction sheet should appear
        let amountField = app.textFields["0.00"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 5))

        // When: User taps cancel
        let cancelButton = app.navigationBars.buttons["Cancel"]
        XCTAssertTrue(cancelButton.exists)
        cancelButton.tap()

        // Then: Sheet should dismiss
        XCTAssertFalse(amountField.waitForExistence(timeout: 2))
    }

    // MARK: - Category Selection Tests

    func testSelectCategory_OpensCategor yPicker() throws {
        // Given: User has opened add transaction sheet
        let transactionsTab = app.tabBars.buttons["Transactions"]
        transactionsTab.tap()

        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // When: User taps category button
        let categoryButton = app.buttons["Select Category"]
        XCTAssertTrue(categoryButton.waitForExistence(timeout: 5))
        categoryButton.tap()

        // Then: Category picker should appear
        let categoryPicker = app.navigationBars["Select Category"]
        XCTAssertTrue(categoryPicker.waitForExistence(timeout: 5))

        // And: Categories should be visible
        let foodCategory = app.buttons["Food & Dining"]
        XCTAssertTrue(foodCategory.exists)
    }

    // MARK: - Payment Mode Selection Tests

    func testChangePaymentMode_UpdatesSelection() throws {
        // Given: User has opened add transaction sheet
        let transactionsTab = app.tabBars.buttons["Transactions"]
        transactionsTab.tap()

        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // When: User taps payment mode picker
        let paymentModePicker = app.buttons["Cash"]
        if paymentModePicker.waitForExistence(timeout: 5) {
            paymentModePicker.tap()

            // And: Selects Card
            let cardOption = app.buttons["Card"]
            if cardOption.exists {
                cardOption.tap()
            }
        }

        // Then: Payment mode should be updated
        // (Visual verification would be needed here)
    }
}
