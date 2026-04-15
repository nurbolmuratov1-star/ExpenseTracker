//
//  EditExpenseView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 31.03.2026.
//

import SwiftUI
import SwiftData

struct EditExpenseView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let expense: Expense

    @Query private var categories: [Category]

    @State private var amountText: String
    @State private var note: String
    @State private var date: Date
    @State private var selectedCategory: Category?

    init(expense: Expense) {
        self.expense = expense
        _amountText = State(initialValue: String(format: "%.0f", expense.amount))
        _note = State(initialValue: expense.note)
        _date = State(initialValue: expense.date)
        _selectedCategory = State(initialValue: expense.category)
    }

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
                    TextField("Описание", text: $note)
                }

                Section("Дата") {
                    DatePicker("Дата", selection: $date, displayedComponents: .date)
                        .labelsHidden()
                }

                Section("Категория") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(categories) { category in
                                CategoryChip(
                                    category: category,
                                    isSelected: selectedCategory?.id == category.id
                                )
                                .onTapGesture { selectedCategory = category }
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 2)
                    }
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
                }
            }
        }
    }

    private func save() {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")) else { return }
        expense.amount = amount
        expense.note = note
        expense.date = date
        expense.category = selectedCategory
        try? context.save()
        dismiss()
    }
}
