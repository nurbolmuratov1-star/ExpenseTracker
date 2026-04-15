//
//  HomeView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query private var categories: [Category]
    @Query private var expenses: [Expense]

    @State private var showAddExpense = false
    @State private var showAddCategory = false

    private var currentMonthExpenses: Double {
        let calendar = Calendar.current
        let now = Date()
        return expenses
            .filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }

    let columns = Array(repeating: GridItem(.flexible(), spacing: 16), count: 2)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // — Карточка общей суммы —
                    totalCard

                    // — Сетка категорий —
                    if categories.isEmpty {
                        emptyState
                    } else {
                        categoriesGrid
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
            .navigationTitle("Расходы")
            .navigationBarTitleDisplayMode(.inline) // ← было .automatic, меняем на .inline
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Расходы")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddCategory = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                            .fontWeight(.medium)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                addButton
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView()
            }
            .sheet(isPresented: $showAddCategory) {
                AddCategoryView()
            }
        }
    }

    // MARK: - Total Card

    private var totalCard: some View {
        VStack(spacing: 6) {
            Text("В этом месяце")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(currentMonthExpenses, format: .currency(code: "KZT"))
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(.white.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Categories Grid

    private var categoriesGrid: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Категории")
                .font(.title3)
                .fontWeight(.semibold)

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(categories) { category in
                    NavigationLink(destination: CategoryDetailView(category: category)) {
                        CategoryCard(category: category)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Нет категорий")
                .font(.headline)

            Text("Нажми + в правом верхнем углу\nчтобы создать первую категорию")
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
                    .font(.title3)
                    .fontWeight(.semibold)
                Text("Добавить расход")
                    .font(.headline)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [.blue, .blue.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: 20)
            )
            .shadow(color: .blue.opacity(0.35), radius: 12, y: 6)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }
}

// MARK: - Category Card

struct CategoryCard: View {
    let category: Category

    private var monthTotal: Double {
        let calendar = Calendar.current
        let now = Date()
        return category.expenses
            .filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: category.icon)
                    .font(.title3)
                    .frame(width: 40, height: 40)
                    .background(category.color.opacity(0.15))
                    .foregroundStyle(category.color)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Spacer()
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(category.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(monthTotal, format: .currency(code: "KZT"))
                    .font(.callout)
                    .fontWeight(.semibold)
                    .foregroundStyle(category.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(category.color.opacity(0.2), lineWidth: 1)
        )
    }
}
