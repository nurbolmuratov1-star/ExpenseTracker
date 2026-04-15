//
//  AnalyticsView.swift
//  ExpenseTracker
//
//  Created by Nurbol on 30.03.2026.
//

import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Query private var expenses: [Expense]
    @Query private var categories: [Category]
    @State private var selectedPeriod: Period = .month

    enum Period: String, CaseIterable {
        case week = "Неделя"
        case month = "Месяц"
    }

    private var filtered: [Expense] {
        let calendar = Calendar.current
        let now = Date()
        return expenses.filter {
            switch selectedPeriod {
            case .week:
                return calendar.isDate($0.date, equalTo: now, toGranularity: .weekOfYear)
            case .month:
                return calendar.isDate($0.date, equalTo: now, toGranularity: .month)
            }
        }
    }

    private var totalAmount: Double {
        filtered.reduce(0) { $0 + $1.amount }
    }

    private var categoryTotals: [(category: Category, total: Double)] {
        categories.compactMap { cat in
            let total = filtered
                .filter { $0.category?.id == cat.id }
                .reduce(0) { $0 + $1.amount }
            return total > 0 ? (cat, total) : nil
        }
        .sorted { $0.total > $1.total }
    }

    // Сравнение с прошлым месяцем
    private var lastMonthTotal: Double {
        let calendar = Calendar.current
        guard let lastMonth = calendar.date(byAdding: .month, value: -1, to: Date()) else { return 0 }
        return expenses
            .filter { calendar.isDate($0.date, equalTo: lastMonth, toGranularity: .month) }
            .reduce(0) { $0 + $1.amount }
    }

    private var monthDiff: Double {
        guard lastMonthTotal > 0 else { return 0 }
        return ((totalAmount - lastMonthTotal) / lastMonthTotal) * 100
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Переключатель периода
                    Picker("Период", selection: $selectedPeriod) {
                        ForEach(Period.allCases, id: \.self) {
                            Text($0.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 20)

                    if categoryTotals.isEmpty {
                        emptyState
                    } else {
                        // Кольцевая диаграмма
                        donutChart

                        // Сравнение с прошлым месяцем
                        if selectedPeriod == .month {
                            comparisonCard
                        }

                        // Список категорий
                        categoryList
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .navigationTitle("Аналитика")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Donut Chart

    private var donutChart: some View {
        VStack(spacing: 16) {
            ZStack {
                Chart(categoryTotals, id: \.category.id) { item in
                    SectorMark(
                        angle: .value("Сумма", item.total),
                        innerRadius: .ratio(0.6),
                        angularInset: 2
                    )
                    .foregroundStyle(item.category.color)
                    .cornerRadius(6)
                }
                .frame(height: 240)

                // Центр диаграммы
                VStack(spacing: 4) {
                    Text("Итого")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(totalAmount, format: .currency(code: "KZT"))
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .frame(maxWidth: 120)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    // MARK: - Comparison Card

    private var comparisonCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Этот месяц")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(totalAmount, format: .currency(code: "KZT"))
                    .font(.headline)
                    .fontWeight(.bold)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Прошлый месяц")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(lastMonthTotal, format: .currency(code: "KZT"))
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }

            if lastMonthTotal > 0 {
                VStack(spacing: 2) {
                    Image(systemName: monthDiff >= 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption)
                    Text(String(format: "%.1f%%", abs(monthDiff)))
                        .font(.caption)
                        .fontWeight(.semibold)
                }
                .foregroundStyle(monthDiff >= 0 ? .red : .green)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    (monthDiff >= 0 ? Color.red : Color.green).opacity(0.1),
                    in: RoundedRectangle(cornerRadius: 10)
                )
            }
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal, 20)
    }

    // MARK: - Category List

    private var categoryList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("По категориям")
                .font(.title3)
                .fontWeight(.semibold)
                .padding(.horizontal, 20)

            VStack(spacing: 10) {
                ForEach(categoryTotals, id: \.category.id) { item in
                    HStack(spacing: 14) {
                        Image(systemName: item.category.icon)
                            .font(.body)
                            .frame(width: 38, height: 38)
                            .background(item.category.color.opacity(0.15))
                            .foregroundStyle(item.category.color)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.category.name)
                                .font(.subheadline)
                                .fontWeight(.medium)

                            // Прогресс-бар
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(.systemGray5))
                                        .frame(height: 6)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(item.category.color)
                                        .frame(
                                            width: geo.size.width * (totalAmount > 0 ? item.total / totalAmount : 0),
                                            height: 6
                                        )
                                }
                            }
                            .frame(height: 6)
                        }

                        VStack(alignment: .trailing, spacing: 2) {
                            Text(item.total, format: .currency(code: "KZT"))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text(String(format: "%.0f%%", totalAmount > 0 ? item.total / totalAmount * 100 : 0))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.pie")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("Нет данных")
                .font(.headline)
            Text("Добавь расходы чтобы увидеть аналитику")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }
}
