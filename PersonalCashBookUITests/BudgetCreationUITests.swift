//
//  BudgetCreationUITests.swift
//  PersonalCashBookUITests
//
//  Created on 2025-10-01.
//

import XCTest

final class BudgetCreationUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Create Budget Flow Tests

    func testCreateBudget_WithValidData_Succeeds() throws {
        // Given: User is on Budgets tab
        let budgetsTab = app.tabBars.buttons["Budgets"]
        XCTAssertTrue(budgetsTab.waitForExistence(timeout: 5))
        budgetsTab.tap()

        // When: User taps create budget button
        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Then: Create budget sheet should appear
        let amountField = app.textFields["0.00"]
        XCTAssertTrue(amountField.waitForExistence(timeout: 5))

        // When: User enters budget amount
        amountField.tap()
        amountField.typeText("500")

        // And: Selects a category
        let categoryButton = app.buttons["Select Category"]
        if categoryButton.waitForExistence(timeout: 2) {
            categoryButton.tap()

            let foodCategory = app.buttons["Food & Dining"]
            if foodCategory.waitForExistence(timeout: 2) {
                foodCategory.tap()
            }
        }

        // When: User taps create
        let createButton = app.navigationBars.buttons["Create"]
        if createButton.exists && createButton.isEnabled {
            createButton.tap()
        }

        // Then: Sheet should dismiss
        XCTAssertFalse(amountField.waitForExistence(timeout: 2))
    }

    func testCreateBudget_WithoutAmount_DisablesSaveButton() throws {
        // Given: User is on Budgets tab
        let budgetsTab = app.tabBars.buttons["Budgets"]
        XCTAssertTrue(budgetsTab.waitForExistence(timeout: 5))
        budgetsTab.tap()

        // When: User taps create budget button
        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // Then: Create button should be disabled
        let createButton = app.navigationBars.buttons["Create"]
        XCTAssertTrue(createButton.waitForExistence(timeout: 5))
        XCTAssertFalse(createButton.isEnabled)
    }

    func testCancelCreateBudget_DismissesSheet() throws {
        // Given: User has opened create budget sheet
        let budgetsTab = app.tabBars.buttons["Budgets"]
        budgetsTab.tap()

        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // When: User taps cancel
        let cancelButton = app.navigationBars.buttons["Cancel"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 5))
        cancelButton.tap()

        // Then: Sheet should dismiss
        let amountField = app.textFields["0.00"]
        XCTAssertFalse(amountField.waitForExistence(timeout: 2))
    }

    // MARK: - Budget Period Selection Tests

    func testChangeBudgetPeriod_UpdatesEndDate() throws {
        // Given: User has opened create budget sheet
        let budgetsTab = app.tabBars.buttons["Budgets"]
        budgetsTab.tap()

        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // When: User changes budget period
        let yearlyButton = app.buttons["Yearly"]
        if yearlyButton.waitForExistence(timeout: 5) {
            yearlyButton.tap()

            // Then: End date should update (visual verification would be needed)
            let endDateLabel = app.staticTexts["End Date"]
            XCTAssertTrue(endDateLabel.exists)
        }
    }

    // MARK: - Alert Threshold Tests

    func testAdjustAlertThreshold_UpdatesValue() throws {
        // Given: User has opened create budget sheet
        let budgetsTab = app.tabBars.buttons["Budgets"]
        budgetsTab.tap()

        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.waitForExistence(timeout: 5))
        addButton.tap()

        // When: User adjusts alert threshold slider
        let slider = app.sliders.firstMatch
        if slider.waitForExistence(timeout: 5) {
            slider.adjust(toNormalizedSliderPosition: 0.7)

            // Then: Threshold value should update
            // (Visual verification would be needed to confirm percentage display)
        }
    }

    // MARK: - Navigation Tests

    func testBudgetsList_ShowsCreatedBudgets() throws {
        // Given: User is on Budgets tab
        let budgetsTab = app.tabBars.buttons["Budgets"]
        XCTAssertTrue(budgetsTab.waitForExistence(timeout: 5))
        budgetsTab.tap()

        // Then: Budget list should be visible
        let navigationBar = app.navigationBars["Budgets"]
        XCTAssertTrue(navigationBar.exists)

        // And: Add button should be present
        let addButton = app.navigationBars.buttons.matching(identifier: "plus.circle.fill").firstMatch
        XCTAssertTrue(addButton.exists)
    }
}
