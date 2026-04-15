//
//  ContentView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Главная", systemImage: "house.fill")
                }
            AnalyticsView()
                .tabItem {
                    Label("Аналитика", systemImage: "chart.pie.fill")
                }
            SettingsView()
                .tabItem {
                    Label("Настройки", systemImage: "gearshape.fill")
                }
        }
        .preferredColorScheme(theme.appColorScheme.colorScheme)
    }
}
