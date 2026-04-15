//
//  MockData.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftData
import Foundation

enum MockData {
    static func insertIfNeeded(into context: ModelContext) {
        // Просто добавим несколько тестовых расходов
        // только если уже есть хотя бы одна категория
        let descriptor = FetchDescriptor<Category>()
        let existing = (try? context.fetch(descriptor)) ?? []
        guard existing.isEmpty else { return }
        // Пользователь создаст категории сам — ничего не вставляем
    }
}
