//
//  CarbCalculatorView.swift
//  diabete- care
//
//  Carb Calculator for Diabetes Management
//  Helps users calculate net carbs, glycemic load, and plan insulin dosing
//

import SwiftUI

struct CarbCalculatorView: View {
    @Bindable var viewModel: NutritionViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedFoods: [CalculatorFoodItem] = []
    @State private var showFoodPicker = false
    @State private var searchText = ""
    
    // Calculated totals
    private var totalCarbs: Double {
        selectedFoods.reduce(0) { $0 + ($1.food.carbs * $1.servings) }
    }
    
    private var totalFiber: Double {
        selectedFoods.reduce(0) { $0 + ($1.food.fiber * $1.servings) }
    }
    
    private var totalNetCarbs: Double {
        max(0, totalCarbs - totalFiber)
    }
    
    private var totalCalories: Int {
        selectedFoods.reduce(0) { $0 + Int(Double($1.food.calories) * $1.servings) }
    }
    
    private var totalProtein: Double {
        selectedFoods.reduce(0) { $0 + ($1.food.protein * $1.servings) }
    }
    
    private var totalFat: Double {
        selectedFoods.reduce(0) { $0 + ($1.food.fat * $1.servings) }
    }
    
    private var averageGI: Int {
        guard totalCarbs > 0 else { return 0 }
        let weightedSum = selectedFoods.reduce(0.0) { sum, item in
            sum + (Double(item.food.glycemicIndex) * item.food.carbs * item.servings)
        }
        return Int(weightedSum / totalCarbs)
    }
    
    private var totalGlycemicLoad: Double {
        selectedFoods.reduce(0.0) { sum, item in
            let netCarbs = max(0, item.food.carbs - item.food.fiber) * item.servings
            return sum + (Double(item.food.glycemicIndex) * netCarbs) / 100.0
        }
    }
    
    private var giCategory: GICategory {
        if totalCarbs == 0 || averageGI == 0 {
            return .none
        }
        switch averageGI {
        case 0...55: return .low
        case 56...69: return .medium
        default: return .high
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Card with totals
                CalculatorSummaryCard(
                    netCarbs: totalNetCarbs,
                    totalCarbs: totalCarbs,
                    fiber: totalFiber,
                    calories: totalCalories,
                    averageGI: averageGI,
                    glycemicLoad: totalGlycemicLoad,
                    giCategory: giCategory
                )
                .padding(.horizontal, 16)
                
                // Remaining carbs info
                RemainingCarbsCard(
                    consumed: viewModel.todaysNetCarbs,
                    mealCarbs: totalNetCarbs,
                    dailyGoal: viewModel.dailyGoal.netCarbsGoal
                )
                .padding(.horizontal, 16)
                
                // Selected Foods List
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Selected Foods")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Spacer()
                        
                        if !selectedFoods.isEmpty {
                            Button("Clear All") {
                                withAnimation {
                                    selectedFoods.removeAll()
                                }
                            }
                            .font(.system(size: 13))
                            .foregroundColor(NutritionDesign.Colors.error)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    if selectedFoods.isEmpty {
                        EmptyCalculatorView(onAddFood: { showFoodPicker = true })
                            .padding(.horizontal, 16)
                    } else {
                        VStack(spacing: 10) {
                            ForEach($selectedFoods) { $item in
                                CalculatorFoodRow(
                                    item: $item,
                                    onRemove: {
                                        withAnimation {
                                            selectedFoods.removeAll { $0.id == item.id }
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
                
                // Add Food Button
                Button {
                    showFoodPicker = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                        Text("Add Food")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(NutritionDesign.Colors.primary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(NutritionDesign.Colors.primary10)
                    .cornerRadius(14)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                
                // Macro Breakdown
                if !selectedFoods.isEmpty {
                    MacroBreakdownCard(
                        protein: totalProtein,
                        carbs: totalCarbs,
                        fat: totalFat,
                        fiber: totalFiber
                    )
                    .padding(.horizontal, 16)
                }
                
                // GI Tips
                GITipsCard(giCategory: giCategory, netCarbs: totalNetCarbs)
                    .padding(.horizontal, 16)
                
                Spacer()
                    .frame(height: 100)
            }
            .padding(.top, 16)
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle("Carb Calculator")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") {
                    dismiss()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(NutritionDesign.Colors.primary)
            }
        }
        .sheet(isPresented: $showFoodPicker) {
            FoodPickerSheet(
                viewModel: viewModel,
                onFoodSelected: { food in
                    withAnimation {
                        selectedFoods.append(CalculatorFoodItem(food: food))
                    }
                }
            )
        }
    }
}

// MARK: - Calculator Food Item

struct CalculatorFoodItem: Identifiable {
    let id = UUID()
    let food: FoodItem
    var servings: Double = 1.0
}

// MARK: - Calculator Summary Card

private struct CalculatorSummaryCard: View {
    let netCarbs: Double
    let totalCarbs: Double
    let fiber: Double
    let calories: Int
    let averageGI: Int
    let glycemicLoad: Double
    let giCategory: GICategory
    
    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "function")
                        .font(.system(size: 18))
                        .foregroundColor(NutritionDesign.Colors.primary)
                    
                    Text("Meal Calculation")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                
                Spacer()
                
                GIBadge(giCategory: giCategory, giValue: averageGI, showValue: true, size: .medium)
            }
            
            // Main Stats
            HStack(spacing: 0) {
                // Net Carbs (Primary)
                VStack(spacing: 4) {
                    Text("\(Int(netCarbs))")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    
                    Text("Net Carbs (g)")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 50)
                
                // Glycemic Load
                VStack(spacing: 4) {
                    Text("\(Int(glycemicLoad))")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(giCategory.color)
                    
                    Text("Glycemic Load")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 50)
                
                // Calories
                VStack(spacing: 4) {
                    Text("\(calories)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.calories)
                    
                    Text("Calories")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
            
            Divider()
            
            // Carb Breakdown
            HStack {
                HStack(spacing: 8) {
                    Text("Total Carbs:")
                        .font(.system(size: 13))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    Text("\(Int(totalCarbs))g")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                
                Text("−")
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
                
                HStack(spacing: 8) {
                    Text("Fiber:")
                        .font(.system(size: 13))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    Text("\(Int(fiber))g")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.fiber)
                }
                
                Text("=")
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
                
                HStack(spacing: 4) {
                    Text("\(Int(netCarbs))g")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    Text("net")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                }
            }
        }
        .bevelCard()
    }
}

// MARK: - Remaining Carbs Card

private struct RemainingCarbsCard: View {
    let consumed: Double
    let mealCarbs: Double
    let dailyGoal: Double
    
    private var totalAfterMeal: Double {
        consumed + mealCarbs
    }
    
    private var remaining: Double {
        max(0, dailyGoal - totalAfterMeal)
    }
    
    private var isOverLimit: Bool {
        totalAfterMeal > dailyGoal
    }
    
    private var progress: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(totalAfterMeal / dailyGoal, 1.5)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Daily Carb Budget")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Spacer()
                
                Text(isOverLimit ? "Over Limit!" : "\(Int(remaining))g remaining")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isOverLimit ? NutritionDesign.Colors.error : NutritionDesign.Colors.success)
            }
            
            // Progress visualization
            VStack(spacing: 8) {
                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Background
                        RoundedRectangle(cornerRadius: 4)
                            .fill(NutritionDesign.Colors.border)
                            .frame(height: 10)
                        
                        // Already consumed
                        RoundedRectangle(cornerRadius: 4)
                            .fill(NutritionDesign.Colors.carbs.opacity(0.5))
                            .frame(width: min(geo.size.width * (consumed / dailyGoal), geo.size.width), height: 10)
                        
                        // This meal (stacked on top)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(isOverLimit ? NutritionDesign.Colors.error : NutritionDesign.Colors.carbs)
                            .frame(width: min(geo.size.width * progress, geo.size.width), height: 10)
                    }
                }
                .frame(height: 10)
                
                // Legend
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(NutritionDesign.Colors.carbs.opacity(0.5))
                            .frame(width: 8, height: 8)
                        Text("Already eaten: \(Int(consumed))g")
                            .font(.system(size: 10))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(NutritionDesign.Colors.carbs)
                            .frame(width: 8, height: 8)
                        Text("This meal: \(Int(mealCarbs))g")
                            .font(.system(size: 10))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text("Goal: \(Int(dailyGoal))g")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                }
            }
        }
        .padding(14)
        .background(isOverLimit ? NutritionDesign.Colors.error.opacity(0.08) : NutritionDesign.Colors.cardBackground)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isOverLimit ? NutritionDesign.Colors.error.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}

// MARK: - Calculator Food Row

private struct CalculatorFoodRow: View {
    @Binding var item: CalculatorFoodItem
    let onRemove: () -> Void
    
    private var netCarbs: Double {
        max(0, item.food.carbs - item.food.fiber) * item.servings
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // GI indicator
            Circle()
                .fill(item.food.giCategory.color)
                .frame(width: 10, height: 10)
            
            // Food info
            VStack(alignment: .leading, spacing: 2) {
                Text(item.food.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                    .lineLimit(1)
                
                HStack(spacing: 6) {
                    Text("\(Int(netCarbs))g net carbs")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    
                    Text("•")
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                    
                    Text("GI: \(item.food.glycemicIndex)")
                        .font(.system(size: 11))
                        .foregroundColor(item.food.giCategory.color)
                }
            }
            
            Spacer()
            
            // Serving adjuster
            HStack(spacing: 8) {
                Button {
                    if item.servings > 0.5 {
                        item.servings -= 0.5
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .frame(width: 28, height: 28)
                        .background(NutritionDesign.Colors.sectionBackground)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                
                Text("\(item.servings, specifier: "%.1f")")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                    .frame(width: 32)
                
                Button {
                    item.servings += 0.5
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(NutritionDesign.Colors.primary)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            
            // Remove button
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
                    .frame(width: 24, height: 24)
                    .background(NutritionDesign.Colors.sectionBackground)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .bevelCardSmall()
    }
}

// MARK: - Empty Calculator View

private struct EmptyCalculatorView: View {
    let onAddFood: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "plus.circle.dashed")
                .font(.system(size: 48))
                .foregroundColor(NutritionDesign.Colors.textTertiary)
            
            Text("Add foods to calculate carbs")
                .font(.system(size: 15))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            Text("Track your net carbs and glycemic load for better blood sugar management")
                .font(.system(size: 12))
                .foregroundColor(NutritionDesign.Colors.textTertiary)
                .multilineTextAlignment(.center)
            
            Button(action: onAddFood) {
                Text("Add Food")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.primary)
            }
            .buttonStyle(.plain)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(NutritionDesign.Colors.sectionBackground)
        .cornerRadius(16)
    }
}

// MARK: - Macro Breakdown Card

private struct MacroBreakdownCard: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let fiber: Double
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Macro Breakdown")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Spacer()
            }
            
            HStack(spacing: 0) {
                MacroItem(name: "Protein", value: protein, color: NutritionDesign.Colors.protein)
                MacroItem(name: "Carbs", value: carbs, color: NutritionDesign.Colors.carbs)
                MacroItem(name: "Fat", value: fat, color: NutritionDesign.Colors.fat)
                MacroItem(name: "Fiber", value: fiber, color: NutritionDesign.Colors.fiber)
            }
        }
        .bevelCard(cornerRadius: 14, padding: 14)
    }
}

private struct MacroItem: View {
    let name: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text("\(Int(value))g")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
            
            Text(name)
                .font(.system(size: 10))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - GI Tips Card

private struct GITipsCard: View {
    let giCategory: GICategory
    let netCarbs: Double
    
    private var tip: String {
        if netCarbs == 0 {
            return "Add foods to see personalized tips for blood sugar management."
        }
        
        switch giCategory {
        case .low:
            return "Great choice! Low GI foods help maintain stable blood sugar levels. This meal should have minimal impact on your glucose."
        case .medium:
            return "Moderate GI meal. Consider adding more fiber or protein to slow glucose absorption."
        case .high:
            return "High GI detected. Try pairing with protein, fat, or fiber to reduce blood sugar spikes. Consider smaller portions."
        case .none:
            return "Zero or very low carb meal - excellent for blood sugar control!"
        }
    }
    
    private var icon: String {
        switch giCategory {
        case .low, .none: return "lightbulb.fill"
        case .medium: return "exclamationmark.circle.fill"
        case .high: return "exclamationmark.triangle.fill"
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(giCategory.color)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Blood Sugar Tip")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Text(tip)
                    .font(.system(size: 12))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                    .lineLimit(nil)
            }
        }
        .padding(14)
        .background(giCategory.color.opacity(0.08))
        .cornerRadius(12)
    }
}

// MARK: - Food Picker Sheet

struct FoodPickerSheet: View {
    @Bindable var viewModel: NutritionViewModel
    let onFoodSelected: (FoodItem) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText = ""
    @State private var selectedGIFilter: GICategory? = nil
    
    private var filteredFoods: [FoodItem] {
        var results = viewModel.foodItems
        
        if !searchText.isEmpty {
            results = results.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        if let filter = selectedGIFilter {
            results = results.filter { $0.giCategory == filter }
        }
        
        return results
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                NutritionSearchBar(
                    text: $searchText,
                    placeholder: "Search foods...",
                    onSubmit: {}
                )
                .padding(.horizontal, 16)
                .padding(.top, 12)
                
                // GI Filter
                GIFilterChips(selectedFilter: $selectedGIFilter, showAll: true)
                    .padding(.vertical, 12)
                
                // Food list
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(filteredFoods) { food in
                            FoodPickerRow(food: food) {
                                onFoodSelected(food)
                                dismiss()
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
            .background(NutritionDesign.Colors.background)
            .navigationTitle("Add Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
            }
        }
    }
}

private struct FoodPickerRow: View {
    let food: FoodItem
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // GI indicator
                Circle()
                    .fill(food.giCategory.color)
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(food.name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    HStack(spacing: 8) {
                        Text("\(Int(food.netCarbs))g net carbs")
                            .font(.system(size: 12))
                            .foregroundColor(NutritionDesign.Colors.carbs)
                        
                        Text("•")
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                        
                        Text("\(food.calories) kCal")
                            .font(.system(size: 12))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        if food.glycemicIndex > 0 {
                            Text("•")
                                .foregroundColor(NutritionDesign.Colors.textTertiary)
                            
                            Text("GI: \(food.glycemicIndex)")
                                .font(.system(size: 12))
                                .foregroundColor(food.giCategory.color)
                        }
                    }
                }
                
                Spacer()
                
                // Diabetic-friendly indicator
                if food.isDiabeticFriendly {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundColor(GICategory.low.color)
                }
                
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(NutritionDesign.Colors.primary)
            }
            .padding(12)
            .background(NutritionDesign.Colors.cardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

