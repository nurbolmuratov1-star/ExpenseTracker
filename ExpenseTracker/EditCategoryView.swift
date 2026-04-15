//
//  EditCategoryView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI
import SwiftData

struct EditCategoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let category: Category

    @State private var name: String
    @State private var selectedColor: Color
    @State private var selectedIcon: String

    let icons = [
        "cart.fill", "car.fill", "house.fill", "fork.knife",
        "heart.fill", "gamecontroller.fill", "bag.fill",
        "airplane", "book.fill", "music.note", "dumbbell.fill",
        "pawprint.fill", "cup.and.saucer.fill", "tv.fill",
        "cross.fill", "gift.fill", "creditcard.fill", "ellipsis.circle.fill"
    ]

    let columns = Array(repeating: GridItem(.flexible()), count: 5)

    init(category: Category) {
        self.category = category
        _name = State(initialValue: category.name)
        _selectedColor = State(initialValue: category.color)
        _selectedIcon = State(initialValue: category.icon)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Название") {
                    TextField("Название", text: $name)
                }

                Section("Цвет") {
                    ColorPicker("Выбери цвет", selection: $selectedColor, supportsOpacity: false)
                }

                Section("Иконка") {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(icons, id: \.self) { icon in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedIcon == icon
                                              ? selectedColor.opacity(0.2)
                                              : Color(.systemGray6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(selectedIcon == icon ? selectedColor : .clear, lineWidth: 2)
                                        )

                                    Image(systemName: icon)
                                        .font(.title2)
                                        .foregroundStyle(selectedIcon == icon ? selectedColor : .secondary)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                                .frame(width: 52, height: 52) // ← фиксированный размер
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedIcon = icon
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .frame(height: 230)
                }
            }
            .navigationTitle("Редактировать")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                        .fontWeight(.semibold)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        category.name = name.trimmingCharacters(in: .whitespaces)
        category.icon = selectedIcon
        category.colorHex = UIColor(selectedColor).toHex()
        try? context.save()
        dismiss()
    }
}
