//
//  Category.swift
//  PersonalCashBook
//
//  Created on 2025-09-30.
//

import Foundation
import FirebaseFirestore

enum CategoryType: String, Codable {
    case predefined = "Predefined"
    case custom = "Custom"
}

struct Category: Codable, Identifiable {
    @DocumentID var id: String?
    var name: String
    var icon: String // SF Symbol name
    var color: String // Hex code
    var type: CategoryType

    init(
        id: String? = nil,
        name: String,
        icon: String,
        color: String,
        type: CategoryType = .predefined
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.color = color
        self.type = type
    }

    // Predefined categories
    static let predefinedCategories: [Category] = [
        Category(name: "Food & Dining", icon: "fork.knife", color: "#FF6B6B"),
        Category(name: "Shopping", icon: "cart.fill", color: "#4ECDC4"),
        Category(name: "Transportation", icon: "car.fill", color: "#45B7D1"),
        Category(name: "Entertainment", icon: "film.fill", color: "#F7B731"),
        Category(name: "Bills & Utilities", icon: "doc.text.fill", color: "#5F27CD"),
        Category(name: "Healthcare", icon: "heart.fill", color: "#EE5A6F"),
        Category(name: "Education", icon: "book.fill", color: "#0FB9B1"),
        Category(name: "Salary", icon: "dollarsign.circle.fill", color: "#26DE81"),
        Category(name: "Investment", icon: "chart.line.uptrend.xyaxis", color: "#20BF6B"),
        Category(name: "Other", icon: "ellipsis.circle.fill", color: "#95A5A6")
    ]
}
