//
//  ExpenseTrackerApp.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI
import SwiftData

@main
struct ExpenseTrackerApp: App {
    @StateObject private var theme = ThemeManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(theme.appColorScheme.colorScheme)
        }
        .modelContainer(for: [Category.self, Expense.self])
    }
}
