//
//  Category.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftData
import SwiftUI

@Model
final class Category {
    var name: String
    var icon: String
    var colorHex: String

    @Relationship(deleteRule: .cascade, inverse: \Expense.category)
    var expenses: [Expense] = []

    init(name: String, icon: String, colorHex: String) {
        self.name = name
        self.icon = icon
        self.colorHex = colorHex
    }

    var color: Color {
        Color(hex: colorHex)
    }

    var totalAmount: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
}
