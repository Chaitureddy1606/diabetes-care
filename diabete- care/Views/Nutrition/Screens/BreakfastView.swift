//
//  BreakfastView.swift
//  diabete- care
//
//  Breakfast Tracking Screen - Enhanced for Diabetes Care
//

import SwiftUI

struct BreakfastView: View {
    @Bindable var viewModel: NutritionViewModel
    @State private var selectedDate: Date = Date()
    
    let onAddFood: () -> Void
    let onFoodTap: (MealFoodItem) -> Void
    let onScanMeal: () -> Void
    let onScanBarcode: () -> Void
    var onCarbCalculator: (() -> Void)? = nil
    
    private var breakfastMeals: [NutritionMealEntry] {
        viewModel.mealEntries.filter { 
            $0.type == .breakfast && 
            Calendar.current.isDate($0.date, inSameDayAs: selectedDate) 
        }
    }
    
    private var totalCalories: Int {
        breakfastMeals.reduce(0) { $0 + $1.totalCalories }
    }
    
    private var totalNetCarbs: Double {
        breakfastMeals.reduce(0) { $0 + $1.totalNetCarbs }
    }
    
    private var averageGI: Int {
        let mealsWithCarbs = breakfastMeals.filter { $0.totalCarbs > 0 }
        guard !mealsWithCarbs.isEmpty else { return 0 }
        return mealsWithCarbs.reduce(0) { $0 + $1.averageGI } / mealsWithCarbs.count
    }
    
    private var giCategory: GICategory {
        if totalNetCarbs == 0 || averageGI == 0 {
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
            VStack(spacing: NutritionDesign.Spacing.lg) {
                // Header Card with Diabetes Info
                BreakfastHeaderCardWithGI(
                    totalCalories: totalCalories,
                    protein: breakfastMeals.reduce(0) { $0 + $1.totalProtein },
                    carbs: breakfastMeals.reduce(0) { $0 + $1.totalCarbs },
                    fat: breakfastMeals.reduce(0) { $0 + $1.totalFat },
                    fiber: breakfastMeals.reduce(0) { $0 + $1.totalFiber },
                    netCarbs: totalNetCarbs,
                    averageGI: averageGI,
                    giCategory: giCategory
                )
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Day Selector
                NutritionDaySelector(selectedDate: $selectedDate)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Today's Breakfast Section
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "Today's Breakfast",
                        actionTitle: breakfastMeals.isEmpty ? nil : "Edit",
                        action: nil
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    if breakfastMeals.isEmpty {
                        // Empty State
                        VStack(spacing: NutritionDesign.Spacing.md) {
                            Image(systemName: "sun.horizon")
                                .font(.system(size: 48))
                                .foregroundColor(NutritionDesign.Colors.breakfast.opacity(0.5))
                            
                            Text("No breakfast logged yet")
                                .font(NutritionDesign.Typography.headline)
                                .foregroundColor(NutritionDesign.Colors.textPrimary)
                            
                            Text("Tap the button below to add your meal")
                                .font(NutritionDesign.Typography.body)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                            
                            // Diabetes tip
                            HStack(spacing: 8) {
                                Image(systemName: "lightbulb.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(red: 1.0, green: 0.75, blue: 0.0))
                                
                                Text("Tip: Start your day with low-GI foods for stable blood sugar")
                                    .font(.system(size: 12))
                                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                            }
                            .padding(12)
                            .background(Color(red: 1.0, green: 0.98, blue: 0.92))
                            .cornerRadius(10)
                        }
                        .padding(.vertical, NutritionDesign.Spacing.xl)
                    } else {
                        // Food Items List with GI info
                        VStack(spacing: NutritionDesign.Spacing.sm) {
                            ForEach(breakfastMeals) { meal in
                                ForEach(meal.foodItems) { item in
                                    BreakfastFoodItemCardWithGI(item: item) {
                                        onFoodTap(item)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                // Quick Actions with Carb Calculator
                VStack(spacing: NutritionDesign.Spacing.md) {
                    Text("Quick Actions")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScanActionButtons(
                        onScanMeal: onScanMeal,
                        onScanBarcode: onScanBarcode,
                        onCarbCalculator: onCarbCalculator
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                // Diabetic-Friendly Breakfast Suggestions
                VStack(spacing: NutritionDesign.Spacing.md) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 14))
                                .foregroundColor(GICategory.low.color)
                            
                            Text("Diabetic-Friendly Breakfast")
                                .font(NutritionDesign.Typography.footnoteBold)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                        
                        Spacer()
                        
                        Text("Low GI")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(GICategory.low.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(GICategory.low.color.opacity(0.12))
                            .cornerRadius(10)
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: NutritionDesign.Spacing.md) {
                            ForEach(viewModel.diabeticFriendlySuggestions.filter { $0.mealType == .breakfast }.prefix(4)) { meal in
                                SuggestionCardWithGI(meal: meal) {
                                    // Handle tap
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                Spacer()
                    .frame(height: NutritionDesign.Spacing.huge)
            }
            .padding(.top, NutritionDesign.Spacing.md)
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle("Breakfast")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: onAddFood) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.primary)
                }
            }
        }
    }
}

// MARK: - Breakfast Header Card (NakaFit Style with Boy Image)

struct BreakfastHeaderCard: View {
    let totalCalories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            // Banner with Boy eating apple (NakaFit Style - light green/yellow background)
            ZStack {
                RoundedRectangle(cornerRadius: NutritionDesign.Radius.lg)
                    .fill(Color(red: 0.95, green: 0.98, blue: 0.85))
                    .frame(height: 180)
                
                HStack {
                    VStack(alignment: .leading, spacing: NutritionDesign.Spacing.xs) {
                        Text("Track Your")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        Text("Nutrition")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("Monitor calories,\nand vitamins.")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                            .lineSpacing(2)
                        
                        Button(action: {}) {
                            Text("Start Now")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.black)
                                .cornerRadius(20)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Spacer()
                    
                    // Boy with apple image from assets
                    Image("BreakfastBoy")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 160)
                        .padding(.trailing, -10)
                }
                .padding(NutritionDesign.Spacing.lg)
            }
            .clipShape(RoundedRectangle(cornerRadius: NutritionDesign.Radius.lg))
            
            // Calorie Intake Bar
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Calorie Intake")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        Text("\(totalCalories)")
                            .font(NutritionDesign.Typography.title3)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("kCal")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                // Macro breakdown pills
                HStack(spacing: NutritionDesign.Spacing.sm) {
                    MacroPill(name: "P", value: Int(protein), color: NutritionDesign.Colors.protein)
                    MacroPill(name: "C", value: Int(carbs), color: NutritionDesign.Colors.carbs)
                    MacroPill(name: "F", value: Int(fat), color: NutritionDesign.Colors.fat)
                }
            }
            .padding(NutritionDesign.Spacing.md)
            .background(NutritionDesign.Colors.cardBackground)
            .cornerRadius(NutritionDesign.Radius.md)
        }
    }
}

// MARK: - Macro Pill

struct MacroPill: View {
    let name: String
    let value: Int
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text("\(value)g")
                .font(NutritionDesign.Typography.caption1)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.1))
        .cornerRadius(NutritionDesign.Radius.full)
    }
}

// MARK: - Breakfast Food Item Card

struct BreakfastFoodItemCard: View {
    let item: MealFoodItem
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Food Image
                FoodImagePlaceholder(size: 56, cornerRadius: NutritionDesign.Radius.sm)
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.foodName)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(1)
                    
                    Text("\(item.servings, specifier: "%.1f") serving • \(Int(item.servingSize))\(item.servingUnit)")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(item.totalCalories)")
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text("kCal")
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Breakfast Header Card with GI (Enhanced for Diabetes)

struct BreakfastHeaderCardWithGI: View {
    let totalCalories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    let fiber: Double
    let netCarbs: Double
    let averageGI: Int
    let giCategory: GICategory
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            // Banner with Boy eating apple (NakaFit Style)
            ZStack {
                RoundedRectangle(cornerRadius: NutritionDesign.Radius.lg)
                    .fill(Color(red: 0.95, green: 0.98, blue: 0.85))
                    .frame(height: 180)
                
                HStack {
                    VStack(alignment: .leading, spacing: NutritionDesign.Spacing.xs) {
                        Text("Track Your")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        Text("Nutrition")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Text("Monitor carbs,\nand blood sugar.")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                            .lineSpacing(2)
                        
                        Button(action: {}) {
                            Text("Start Now")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.black)
                                .cornerRadius(20)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Spacer()
                    
                    // Boy with apple image from assets
                    Image("BreakfastBoy")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 160)
                        .padding(.trailing, -10)
                }
                .padding(NutritionDesign.Spacing.lg)
            }
            .clipShape(RoundedRectangle(cornerRadius: NutritionDesign.Radius.lg))
            
            // Diabetes-focused stats bar
            HStack(spacing: 12) {
                // Calories
                VStack(alignment: .leading, spacing: 2) {
                    Text("Calories")
                        .font(.system(size: 10))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    HStack(alignment: .bottom, spacing: 2) {
                        Text("\(totalCalories)")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.calories)
                        Text("kCal")
                            .font(.system(size: 9))
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                            .padding(.bottom, 2)
                    }
                }
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 32)
                
                // Net Carbs (Most important for diabetics)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Net Carbs")
                        .font(.system(size: 10))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    HStack(alignment: .bottom, spacing: 2) {
                        Text("\(Int(netCarbs))")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.carbs)
                        Text("g")
                            .font(.system(size: 9))
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                            .padding(.bottom, 2)
                    }
                }
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 32)
                
                // GI Badge
                VStack(alignment: .leading, spacing: 2) {
                    Text("GI Level")
                        .font(.system(size: 10))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    GIBadge(giCategory: giCategory, giValue: averageGI, showValue: averageGI > 0, size: .small)
                }
                
                Spacer()
                
                // Macro pills
                VStack(spacing: 4) {
                    HStack(spacing: 6) {
                        MacroPillSmall(value: Int(protein), color: NutritionDesign.Colors.protein, label: "P")
                        MacroPillSmall(value: Int(carbs), color: NutritionDesign.Colors.carbs, label: "C")
                    }
                    HStack(spacing: 6) {
                        MacroPillSmall(value: Int(fat), color: NutritionDesign.Colors.fat, label: "F")
                        MacroPillSmall(value: Int(fiber), color: NutritionDesign.Colors.fiber, label: "Fi")
                    }
                }
            }
            .padding(NutritionDesign.Spacing.md)
            .background(NutritionDesign.Colors.cardBackground)
            .cornerRadius(NutritionDesign.Radius.md)
        }
    }
}

// MARK: - Small Macro Pill

private struct MacroPillSmall: View {
    let value: Int
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 3) {
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(color)
            Text("\(value)")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Breakfast Food Item Card with GI

struct BreakfastFoodItemCardWithGI: View {
    let item: MealFoodItem
    let onTap: () -> Void
    
    // Get appropriate image from assets
    private var mealImageName: String {
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(item.foodName.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: NutritionDesign.Spacing.md) {
                // Food Image with GI badge
                ZStack(alignment: .topLeading) {
                    Image(mealImageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 60, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: NutritionDesign.Radius.sm))
                    
                    // GI badge - small
                    GIBadge(giCategory: item.giCategory, giValue: item.glycemicIndex, showValue: true, size: .small)
                        .scaleEffect(0.75)
                        .offset(x: -4, y: -4)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.foodName)
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(1)
                    
                    // Serving info
                    Text("\(item.servings, specifier: "%.1f") serving • \(Int(item.servingSize))\(item.servingUnit)")
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                    
                    // Net carbs and GI
                    HStack(spacing: 8) {
                        HStack(spacing: 2) {
                            Text("\(Int(item.totalNetCarbs))g")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(NutritionDesign.Colors.carbs)
                            Text("net")
                                .font(.system(size: 9))
                                .foregroundColor(NutritionDesign.Colors.textTertiary)
                        }
                        
                        if item.glycemicIndex > 0 {
                            GIBadge(giCategory: item.giCategory, size: .small)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(item.totalCalories)")
                        .font(NutritionDesign.Typography.bodyBold)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text("kCal")
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}
