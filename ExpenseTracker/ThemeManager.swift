//
//  ThemeManager.swift
//  ExpenseTracker
//
//  Created by Nurbol on 31.03.2026.
//

import SwiftUI
import Combine

enum AppColorScheme: String, CaseIterable {
    case light  = "Светлая"
    case dark   = "Тёмная"

    var colorScheme: ColorScheme? {
        switch self {
        case .light:  return .light
        case .dark:   return .dark
        }
    }

    var icon: String {
        switch self {
        case .light:  return "sun.max.fill"
        case .dark:   return "moon.fill"
        }
    }
}

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()
    @AppStorage("colorScheme") var colorSchemeName: String = AppColorScheme.light.rawValue
    var appColorScheme: AppColorScheme {
        AppColorScheme(rawValue: colorSchemeName) ?? .light
    }
}
