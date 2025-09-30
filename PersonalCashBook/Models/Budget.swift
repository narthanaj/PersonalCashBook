//
//  Budget.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import Foundation
import FirebaseFirestore

enum BudgetPeriod: String, Codable, CaseIterable {
    case monthly = "Monthly"
    case yearly = "Yearly"
}

struct Budget: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var category: String
    var amount: Decimal
    var period: BudgetPeriod
    var startDate: Date
    var endDate: Date
    var alertThreshold: Double // 0.0 to 1.0 (percentage)

    init(
        id: String? = nil,
        userId: String,
        category: String,
        amount: Decimal,
        period: BudgetPeriod,
        startDate: Date,
        endDate: Date,
        alertThreshold: Double = 0.8
    ) {
        self.id = id
        self.userId = userId
        self.category = category
        self.amount = amount
        self.period = period
        self.startDate = startDate
        self.endDate = endDate
        self.alertThreshold = alertThreshold
    }
}
