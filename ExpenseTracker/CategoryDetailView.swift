//
//  CategoryDetailView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 31.03.2026.
//

import SwiftUI
import SwiftData

struct CategoryDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let category: Category

    @State private var showAddExpense = false
    @State private var showEditCategory = false
    @State private var expenseToEdit: Expense? = nil
    @State private var showDeleteCategoryAlert = false

    private var sortedExpenses: [Expense] {
        category.expenses.sorted { $0.date > $1.date }
    }

    private var totalAmount: Double {
        category.expenses.reduce(0) { $0 + $1.amount }
    }

    // Группировка по дням
    private var groupedExpenses: [(Date, [Expense])] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: sortedExpenses) {
            calendar.startOfDay(for: $0.date)
        }
        return groups.sorted { $0.key > $1.key }
    }

    var body: some View {
        List {
            // Шапка
            Section {
                headerCard
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            // Группы по дням
            ForEach(groupedExpenses, id: \.0) { date, dayExpenses in
                Section {
                    ForEach(dayExpenses) { expense in
                        ExpenseRow(expense: expense)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                expenseToEdit = expense
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    deleteExpense(expense)
                                } label: {
                                    Label("Удалить", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    expenseToEdit = expense
                                } label: {
                                    Label("Изменить", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                    }
                } header: {
                    Text(date, style: .date)
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .textCase(.uppercase)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showEditCategory = true
                    } label: {
                        Label("Редактировать", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        showDeleteCategoryAlert = true
                    } label: {
                        Label("Удалить категорию", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .fontWeight(.medium)
                }
            }
        }
        .overlay(alignment: .bottom) {
            addButton
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView(preselectedCategory: category)
        }
        .sheet(isPresented: $showEditCategory) {
            EditCategoryView(category: category)
        }
        .sheet(item: $expenseToEdit) { expense in
            EditExpenseView(expense: expense)
        }
        .alert("Удалить категорию?", isPresented: $showDeleteCategoryAlert) {
            Button("Удалить", role: .destructive) {
                context.delete(category)
                try? context.save()
                dismiss()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Все расходы в этой категории тоже будут удалены.")
        }
    }

    // MARK: - Header Card

    private var headerCard: some View {
        HStack(spacing: 16) {
            Image(systemName: category.icon)
                .font(.largeTitle)
                .frame(width: 64, height: 64)
                .background(category.color.opacity(0.15))
                .foregroundStyle(category.color)
                .clipShape(RoundedRectangle(cornerRadius: 18))

            VStack(alignment: .leading, spacing: 4) {
                Text("Всего потрачено")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(totalAmount, format: .currency(code: "KZT"))
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text("\(sortedExpenses.count) операций")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(20)
        .background(category.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(category.color.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Expenses List

    private var expensesList: some View {
        VStack(spacing: 16) {
            ForEach(groupedExpenses, id: \.0) { date, expenses in
                VStack(alignment: .leading, spacing: 8) {
                    Text(date, style: .date)
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .padding(.horizontal, 4)

                    VStack(spacing: 0) {
                        ForEach(Array(expenses.enumerated()), id: \.element.id) { index, expense in
                            ExpenseRow(expense: expense)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    expenseToEdit = expense
                                }
                                .background(Color(.systemBackground))
                                // Кнопка удаления справа
                                .overlay(alignment: .trailing) {
                                    EmptyView()
                                }
                                .contextMenu {
                                    Button {
                                        expenseToEdit = expense
                                    } label: {
                                        Label("Редактировать", systemImage: "pencil")
                                    }
                                    Button(role: .destructive) {
                                        deleteExpense(expense)
                                    } label: {
                                        Label("Удалить", systemImage: "trash")
                                    }
                                }

                            if index < expenses.count - 1 {
                                Divider().padding(.leading, 16)
                            }
                        }
                    }
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }
    
    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("Нет расходов")
                .font(.headline)
            Text("Нажми кнопку ниже чтобы добавить первый расход")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Add Button

    private var addButton: some View {
        Button {
            showAddExpense = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .fontWeight(.semibold)
                Text("Добавить расход")
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(category.color, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: category.color.opacity(0.35), radius: 12, y: 6)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private func deleteExpense(_ expense: Expense) {
        context.delete(expense)
        try? context.save()
    }
}

// MARK: - Expense Row

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text(expense.note.isEmpty ? "Без описания" : expense.note)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Text(expense.date, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(expense.amount, format: .currency(code: "KZT"))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
