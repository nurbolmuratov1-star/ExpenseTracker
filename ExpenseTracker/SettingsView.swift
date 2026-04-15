//
//  SettingsView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 31.03.2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var theme = ThemeManager.shared

    var body: some View {
        NavigationStack {
            List {

                // MARK: - Тема
                Section("Тема оформления") {
                    ForEach(AppColorScheme.allCases, id: \.self) { scheme in
                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                theme.colorSchemeName = scheme.rawValue
                            }
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: scheme.icon)
                                    .font(.body)
                                    .frame(width: 36, height: 36)
                                    .background(Color(.systemGray5))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .foregroundStyle(.primary)

                                Text(scheme.rawValue)
                                    .foregroundStyle(.primary)

                                Spacer()

                                if theme.colorSchemeName == scheme.rawValue {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(.blue)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // MARK: - О приложении
                Section("О приложении") {
                    HStack {
                        Text("Версия")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Разработчик")
                        Spacer()
                        Text("Nurbol")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Настройки")
        }
    }
}
