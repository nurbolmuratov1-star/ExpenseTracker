//
//  AddCategoryView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI
import SwiftData

struct AddCategoryView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var selectedColor: Color = .blue
    @State private var selectedIcon: String = "star.fill"

    let icons = [
        "cart.fill", "car.fill", "house.fill", "fork.knife",
        "heart.fill", "gamecontroller.fill", "bag.fill",
        "airplane", "book.fill", "music.note", "dumbbell.fill",
        "pawprint.fill", "cup.and.saucer.fill", "tv.fill",
        "cross.fill", "gift.fill", "creditcard.fill", "ellipsis.circle.fill"
    ]

    let columns = Array(repeating: GridItem(.flexible()), count: 5)

    var body: some View {
        NavigationStack {
            Form {
                // Название
                Section("Название") {
                    TextField("Например: Продукты", text: $name)
                }

                // Цвет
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

                // Превью
                Section("Превью") {
                    HStack(spacing: 16) {
                        Image(systemName: selectedIcon)
                            .font(.title2)
                            .frame(width: 52, height: 52)
                            .background(selectedColor.opacity(0.15))
                            .foregroundStyle(selectedColor)
                            .clipShape(RoundedRectangle(cornerRadius: 14))

                        Text(name.isEmpty ? "Название категории" : name)
                            .font(.headline)
                            .foregroundStyle(name.isEmpty ? .secondary : .primary)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Новая категория")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Создать") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func save() {
        let category = Category(
            name: name.trimmingCharacters(in: .whitespaces),
            icon: selectedIcon,
            colorHex: UIColor(selectedColor).toHex()
        )
        context.insert(category)
        try? context.save()
        dismiss()
    }
}
