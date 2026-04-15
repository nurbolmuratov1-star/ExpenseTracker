//
//  AddExpenseView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query private var categories: [Category]

    var preselectedCategory: Category? = nil

    @State private var amountText: String = ""
    @State private var note: String = ""
    @State private var date: Date = .now
    @State private var selectedCategory: Category? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("Сумма") {
                    HStack {
                        Text("₸")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 28, weight: .semibold, design: .rounded))
                    }
                    .padding(.vertical, 4)
                }

                Section("Заметка") {
                    TextField("Например: Бензин АЗС", text: $note)
                }

                Section("Дата") {
                    DatePicker("Выберите дату", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                }

                // Показываем выбор категории только если она НЕ задана заранее
                if preselectedCategory == nil {
                    Section("Категория") {
                        if categories.isEmpty {
                            Text("Сначала создай категорию")
                                .foregroundStyle(.secondary)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(categories) { category in
                                        CategoryChip(
                                            category: category,
                                            isSelected: selectedCategory?.id == category.id
                                        )
                                        .onTapGesture {
                                            selectedCategory = category
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 2)
                            }
                        }
                    }
                } else {
                    // Просто показываем в какую категорию добавляем
                    Section("Категория") {
                        HStack(spacing: 12) {
                            Image(systemName: preselectedCategory!.icon)
                                .font(.body)
                                .frame(width: 36, height: 36)
                                .background(preselectedCategory!.color.opacity(0.15))
                                .foregroundStyle(preselectedCategory!.color)
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                            Text(preselectedCategory!.name)
                                .font(.subheadline)
                                .fontWeight(.medium)

                            Spacer()

                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(preselectedCategory!.color)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .onAppear {
                selectedCategory = preselectedCategory
            }
            .navigationTitle("Новый расход")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                        .fontWeight(.semibold)
                        .disabled(!isValid)
                }
            }
        }
    }
    

    private var isValid: Bool {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else { return false }
        return preselectedCategory != nil || selectedCategory != nil
    }

    private func save() {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")) else { return }
        let category = preselectedCategory ?? selectedCategory
        let expense = Expense(amount: amount, date: date, note: note, category: category)
        context.insert(expense)
        try? context.save()
        dismiss()
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let category: Category
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: category.icon)
                .font(.title3)
                .frame(width: 48, height: 48)
                .background(isSelected ? category.color.opacity(0.2) : Color(.systemGray6))
                .foregroundStyle(isSelected ? category.color : .secondary)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isSelected ? category.color : .clear, lineWidth: 2)
                )

            Text(category.name)
                .font(.caption2)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundStyle(isSelected ? category.color : .secondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(width: 56)
        }
        .frame(width: 60)
    }
}
