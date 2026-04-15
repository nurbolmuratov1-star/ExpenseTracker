//
//  Expense.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftData
import Foundation

@Model
final class Expense {
    var amount: Double
    var date: Date
    var note: String
    var category: Category?

    init(amount: Double, date: Date = .now, note: String = "", category: Category? = nil) {
        self.amount = amount
        self.date = date
        self.note = note
        self.category = category
    }
}
