//
//  BreakfastDailyView.swift
//  diabete- care
//
//  Daily Breakfast Log Screen - Based on Nakafit Figma Design
//

import SwiftUI

struct BreakfastDailyView: View {
    @Bindable var viewModel: NutritionViewModel
    @State private var selectedMonth: Date = Date()
    
    let onDayTap: (Date) -> Void
    let onMealTap: (NutritionMealEntry) -> Void
    
    private var calendar: Calendar { Calendar.current }
    
    private var monthString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: selectedMonth)
    }
    
    private var daysInMonth: [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: selectedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedMonth))
        else { return [] }
        
        return range.compactMap { day in
            calendar.date(byAdding: .day, value: day - 1, to: firstDay)
        }
    }
    
    private func getMealsForDate(_ date: Date) -> [NutritionMealEntry] {
        viewModel.mealEntries.filter { 
            $0.type == .breakfast && calendar.isDate($0.date, inSameDayAs: date)
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: NutritionDesign.Spacing.lg) {
                // Month Header
                HStack {
                    Button {
                        withAnimation {
                            selectedMonth = calendar.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                    }
                    
                    Spacer()
                    
                    Text(monthString)
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Spacer()
                    
                    Button {
                        withAnimation {
                            selectedMonth = calendar.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
                        }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Calendar Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: NutritionDesign.Spacing.sm) {
                    // Weekday headers
                    ForEach(["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"], id: \.self) { day in
                        Text(day)
                            .font(NutritionDesign.Typography.caption2)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                            .frame(height: 30)
                    }
                    
                    // Empty cells for offset
                    let firstWeekday = calendar.component(.weekday, from: daysInMonth.first ?? Date()) - 1
                    ForEach(0..<firstWeekday, id: \.self) { _ in
                        Color.clear
                            .frame(height: 44)
                    }
                    
                    // Day cells
                    ForEach(daysInMonth, id: \.self) { date in
                        let meals = getMealsForDate(date)
                        let isToday = calendar.isDateInToday(date)
                        let hasData = !meals.isEmpty
                        
                        DayCell(
                            day: calendar.component(.day, from: date),
                            isToday: isToday,
                            hasData: hasData,
                            calories: meals.reduce(0) { $0 + $1.totalCalories }
                        ) {
                            onDayTap(date)
                        }
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Weekly Stats
                WeeklyStatsCard(viewModel: viewModel)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Recent Entries
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "Recent Entries",
                        actionTitle: nil,
                        action: nil
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    let recentMeals = viewModel.mealEntries
                        .filter { $0.type == .breakfast }
                        .sorted { $0.date > $1.date }
                        .prefix(5)
                    
                    if recentMeals.isEmpty {
                        Text("No recent breakfast entries")
                            .font(NutritionDesign.Typography.body)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                            .padding(.vertical, NutritionDesign.Spacing.xl)
                    } else {
                        VStack(spacing: NutritionDesign.Spacing.sm) {
                            ForEach(Array(recentMeals)) { meal in
                                DailyNutritionMealEntryCard(meal: meal) {
                                    onMealTap(meal)
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                Spacer()
                    .frame(height: NutritionDesign.Spacing.xxl)
            }
            .padding(.top, NutritionDesign.Spacing.md)
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle("Breakfast - Daily")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Day Cell

struct DayCell: View {
    let day: Int
    let isToday: Bool
    let hasData: Bool
    let calories: Int
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(NutritionDesign.Typography.footnote)
                    .foregroundColor(isToday ? .white : NutritionDesign.Colors.textPrimary)
                
                if hasData {
                    Text("\(calories)")
                        .font(.system(size: 8))
                        .foregroundColor(isToday ? .white.opacity(0.8) : NutritionDesign.Colors.primary)
                }
            }
            .frame(width: 44, height: 44)
            .background(
                RoundedRectangle(cornerRadius: NutritionDesign.Radius.sm)
                    .fill(isToday ? NutritionDesign.Colors.primary : (hasData ? NutritionDesign.Colors.primary10 : Color.clear))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Weekly Stats Card

struct WeeklyStatsCard: View {
    @Bindable var viewModel: NutritionViewModel
    
    private var weeklyCalories: Int {
        let calendar = Calendar.current
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
        
        return viewModel.mealEntries
            .filter { $0.type == .breakfast && $0.date >= weekStart }
            .reduce(0) { $0 + $1.totalCalories }
    }
    
    private var weeklyAverage: Int {
        let calendar = Calendar.current
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) ?? Date()
        let daysElapsed = calendar.dateComponents([.day], from: weekStart, to: Date()).day ?? 1
        
        return daysElapsed > 0 ? weeklyCalories / max(daysElapsed, 1) : 0
    }
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            Text("This Week's Summary")
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: NutritionDesign.Spacing.xl) {
                // Total calories
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Calories")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(weeklyCalories)")
                            .font(NutritionDesign.Typography.title3)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                // Daily Average
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Daily Average")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(weeklyAverage)")
                            .font(NutritionDesign.Typography.title3)
                            .foregroundColor(NutritionDesign.Colors.primary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
            }
            
            // Weekly bar chart
            HStack(alignment: .bottom, spacing: NutritionDesign.Spacing.sm) {
                ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { day in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(NutritionDesign.Colors.primary.opacity(Double.random(in: 0.3...1.0)))
                            .frame(width: 24, height: CGFloat.random(in: 20...60))
                        
                        Text(day)
                            .font(NutritionDesign.Typography.caption2)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .bevelCard()
    }
}

// MARK: - Daily Meal Entry Card

struct DailyNutritionMealEntryCard: View {
    let meal: NutritionMealEntry
    let onTap: () -> Void
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d"
        return formatter.string(from: meal.date)
    }
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: meal.date)
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Date badge
                VStack(spacing: 2) {
                    Text(dateString.components(separatedBy: ",").first ?? "")
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    let dayNumber = Calendar.current.component(.day, from: meal.date)
                    Text("\(dayNumber)")
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                .frame(width: 44)
                
                // Food image
                FoodImagePlaceholder(size: 48, cornerRadius: NutritionDesign.Radius.sm)
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.foodItems.map { $0.foodName }.joined(separator: ", "))
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text(timeString)
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                Text("\(meal.totalCalories) kCal")
                    .font(NutritionDesign.Typography.footnoteBold)
                    .foregroundColor(NutritionDesign.Colors.primary)
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}
