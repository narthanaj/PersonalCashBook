//
//  Transaction.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import Foundation
import FirebaseFirestore

enum TransactionType: String, Codable, CaseIterable {
    case income = "Income"
    case expense = "Expense"
}

enum PaymentMode: String, Codable, CaseIterable {
    case cash = "Cash"
    case card = "Card"
    case bankTransfer = "Bank Transfer"
    case digitalWallet = "Digital Wallet"
    case other = "Other"
}

struct Transaction: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var type: TransactionType
    var amount: Decimal
    var category: String
    var paymentMode: PaymentMode
    var date: Date
    var note: String?
    var receiptImageURL: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String? = nil,
        userId: String,
        type: TransactionType,
        amount: Decimal,
        category: String,
        paymentMode: PaymentMode,
        date: Date = Date(),
        note: String? = nil,
        receiptImageURL: String? = nil
    ) {
        self.id = id
        self.userId = userId
        self.type = type
        self.amount = amount
        self.category = category
        self.paymentMode = paymentMode
        self.date = date
        self.note = note
        self.receiptImageURL = receiptImageURL
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
