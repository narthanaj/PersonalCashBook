//
//  User.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import Foundation
import FirebaseFirestore

struct User: Codable, Identifiable {
    @DocumentID var id: String?
    var email: String
    var displayName: String?
    var currency: String
    var createdAt: Date

    init(id: String? = nil, email: String, displayName: String? = nil, currency: String = "USD") {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.currency = currency
        self.createdAt = Date()
    }
}
