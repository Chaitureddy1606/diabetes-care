//
//  YourMealDetailView.swift
//  diabete- care
//
//  Your Meal Detail Nutrition Screen - Enhanced for Diabetes Care
//

import SwiftUI

struct YourMealDetailView: View {
    let food: FoodItem
    let onAddToMeal: (Double) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Hero Image - Full width, edge-to-edge (NakaFit style like image 4)
                Image("FoodDetailPlate")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 380)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .overlay(alignment: .topTrailing) {
                        // GI Badge overlay on image
                        GIBadge(giCategory: food.giCategory, giValue: food.glycemicIndex, showValue: true, size: .large)
                            .padding(16)
                            .padding(.top, 50) // Account for navigation bar
                    }
                
                // Content
                VStack(spacing: 16) {
                    // Title and Calorie
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(food.name)
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                                
                                // Diabetic rating badge
                                DiabeticFriendlyBadge(rating: food.diabeticRating, style: .pill)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(food.calories)")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(NutritionDesign.Colors.primary)
                                Text("kCal")
                                    .font(.system(size: 12))
                                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                            }
                        }
                        
                        // Description
                        Text("Healthy and nutritious meal")
                            .font(.system(size: 14))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        // Tags
                        HStack(spacing: 8) {
                            ForEach(food.tags) { tag in
                                Text(tag.rawValue)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(NutritionDesign.Colors.primary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(NutritionDesign.Colors.primary10)
                                    .cornerRadius(16)
                            }
                            
                            Spacer()
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.system(size: 14))
                                Text("\(Int(food.servingSize))\(food.servingUnit)")
                                    .font(.system(size: 13))
                            }
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // NEW: Diabetes Carb Info Card (Most important for diabetics)
                    DiabetesCarbInfoCard(food: food)
                        .padding(.horizontal, 16)
                    
                    // Nutrition Facts Card
                    SearchFoodNutritionCard(food: food)
                        .padding(.horizontal, 16)
                    
                    // Vitamins & Minerals Card
                    DetailVitaminsCard()
                        .padding(.horizontal, 16)
                    
                    Spacer()
                        .frame(height: 100)
                }
                .padding(.top, 20)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(NutritionDesign.Colors.background)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                NutritionPrimaryButton("Add to Meal", icon: "plus") {
                    onAddToMeal(1.0)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(NutritionDesign.Colors.cardBackground)
        }
    }
}

// MARK: - Diabetes Carb Info Card (NEW - Critical for Diabetics)

struct DiabetesCarbInfoCard: View {
    let food: FoodItem
    
    var body: some View {
        VStack(spacing: 14) {
            // Header with icon
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 18))
                        .foregroundColor(food.diabeticRating.color)
                    
                    Text("Diabetes Info")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                
                Spacer()
                
                // Quick GI indicator
                GIBadge(giCategory: food.giCategory, giValue: food.glycemicIndex, showValue: true, size: .medium)
            }
            
            // Main stats row - Most important metrics
            HStack(spacing: 0) {
                // Net Carbs (Most important for diabetics)
                DiabetesStatItem(
                    value: "\(Int(food.netCarbs))",
                    unit: "g",
                    label: "Net Carbs",
                    color: NutritionDesign.Colors.carbs,
                    icon: "leaf.fill"
                )
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 50)
                
                // Glycemic Index
                DiabetesStatItem(
                    value: food.glycemicIndex > 0 ? "\(food.glycemicIndex)" : "--",
                    unit: "",
                    label: "GI Value",
                    color: food.giCategory.color,
                    icon: "chart.line.uptrend.xyaxis"
                )
                
                // Divider
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 50)
                
                // Glycemic Load
                DiabetesStatItem(
                    value: food.glycemicLoad > 0 ? "\(Int(food.glycemicLoad))" : "--",
                    unit: "",
                    label: "GL Value",
                    color: NutritionDesign.Colors.primary,
                    icon: "gauge.with.dots.needle.bottom.50percent"
                )
            }
            
            Divider()
            
            // Carb breakdown
            VStack(spacing: 10) {
                // Total carbs
                CarbBreakdownRow(
                    label: "Total Carbohydrates",
                    value: "\(Int(food.carbs))g",
                    color: NutritionDesign.Colors.textPrimary
                )
                
                // Fiber (subtracts from carbs)
                CarbBreakdownRow(
                    label: "− Dietary Fiber",
                    value: "\(Int(food.fiber))g",
                    color: NutritionDesign.Colors.fiber
                )
                
                // Net carbs result
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "equal.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(NutritionDesign.Colors.carbs)
                        
                        Text("NET CARBS")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                    }
                    
                    Spacer()
                    
                    Text("\(Int(food.netCarbs))g")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                }
                .padding(.top, 4)
            }
            
            // Sugar breakdown (if applicable)
            if food.sugar > 0 {
                Divider()
                
                VStack(spacing: 8) {
                    CarbBreakdownRow(
                        label: "Total Sugars",
                        value: "\(Int(food.sugar))g",
                        color: Color(red: 0.95, green: 0.5, blue: 0.3)
                    )
                    
                    if food.addedSugar > 0 {
                        CarbBreakdownRow(
                            label: "Added Sugars",
                            value: "\(Int(food.addedSugar))g",
                            color: Color(red: 0.95, green: 0.35, blue: 0.35)
                        )
                    }
                }
            }
            
            // GI Category explanation
            GIExplanationBanner(giCategory: food.giCategory)
        }
        .bevelCard()
    }
}

// MARK: - Diabetes Stat Item

private struct DiabetesStatItem: View {
    let value: String
    let unit: String
    let label: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 2) {
                Text(value)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(color)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .padding(.bottom, 3)
                }
            }
            
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
                
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Carb Breakdown Row

private struct CarbBreakdownRow: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(color)
        }
    }
}

// MARK: - GI Explanation Banner

private struct GIExplanationBanner: View {
    let giCategory: GICategory
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: giCategory.icon)
                .font(.system(size: 16))
                .foregroundColor(giCategory.color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(giCategory == .none ? "Zero Carb Food" : "\(giCategory.rawValue) Glycemic Index")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(giCategory.color)
                
                Text(giCategory.description)
                    .font(.system(size: 11))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
            
            Spacer()
            
            if giCategory != .none {
                Text("GI: \(giCategory.rangeText)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
            }
        }
        .padding(12)
        .background(giCategory.color.opacity(0.08))
        .cornerRadius(10)
    }
}

// MARK: - Search Food Nutrition Card (NakaFit Style)

struct SearchFoodNutritionCard: View {
    let food: FoodItem
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Nutrition Facts")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Macro circles row
            HStack(spacing: 0) {
                MacroCircleDisplay(name: "Protein", value: Int(food.protein), color: NutritionDesign.Colors.protein)
                Spacer()
                MacroCircleDisplay(name: "Carbs", value: Int(food.carbs), color: NutritionDesign.Colors.carbs)
                Spacer()
                MacroCircleDisplay(name: "Fat", value: Int(food.fat), color: NutritionDesign.Colors.fat)
                Spacer()
                MacroCircleDisplay(name: "Fiber", value: Int(food.fiber), color: NutritionDesign.Colors.fiber)
            }
            
            Divider()
            
            // Nutrition rows
            VStack(spacing: 12) {
                NutritionFactRow(name: "Calories", value: "\(food.calories)", dailyValue: nil)
                NutritionFactRow(name: "Total Fat", value: "\(Int(food.fat))g", dailyValue: "\(Int(food.fat / 65 * 100))%")
                NutritionFactRow(name: "Total Carbohydrates", value: "\(Int(food.carbs))g", dailyValue: "\(Int(food.carbs / 250 * 100))%")
                NutritionFactRow(name: "Dietary Fiber", value: "\(Int(food.fiber))g", dailyValue: "\(Int(food.fiber / 25 * 100))%")
                NutritionFactRow(name: "Protein", value: "\(Int(food.protein))g", dailyValue: "\(Int(food.protein / 50 * 100))%")
            }
        }
        .bevelCard()
    }
}

// MARK: - Macro Circle Display

struct MacroCircleDisplay: View {
    let name: String
    let value: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 5)
                    .frame(width: 56, height: 56)
                
                Circle()
                    .trim(from: 0, to: min(Double(value) / 50, 1.0))
                    .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 0) {
                    Text("\(value)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    Text("g")
                        .font(.system(size: 10))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
            }
            
            Text(name)
                .font(.system(size: 11))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
        }
    }
}

// MARK: - Nutrition Fact Row

struct NutritionFactRow: View {
    let name: String
    let value: String
    let dailyValue: String?
    
    var body: some View {
        HStack {
            Text(name)
                .font(.system(size: 14))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            if let dv = dailyValue {
                Text(dv)
                    .font(.system(size: 12))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                    .frame(width: 40, alignment: .trailing)
            }
        }
    }
}

// MARK: - Serving Size Selector (Glassmorphic NakaFit Style)

struct ServingSizeSelector: View {
    @Binding var servings: Double
    let servingSize: Double
    let servingUnit: String
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Serving Size")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            HStack(spacing: 24) {
                // Decrease button
                Button {
                    if servings > 0.5 {
                        withAnimation(.spring(response: 0.3)) {
                            servings -= 0.5
                        }
                    }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(Color.white)
                                .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
                        )
                }
                
                // Serving display
                VStack(spacing: 4) {
                    Text("\(servings, specifier: "%.1f")")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text("serving (\(Int(servingSize * servings))\(servingUnit))")
                        .font(.system(size: 12))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(width: 100)
                
                // Increase button (purple)
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        servings += 0.5
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(
                            Circle()
                                .fill(NutritionDesign.Colors.primary)
                                .shadow(color: NutritionDesign.Colors.primary.opacity(0.4), radius: 8, x: 0, y: 4)
                        )
                }
            }
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        )
    }
}

// MARK: - Macro Nutrient Display

struct MacroNutrientDisplay: View {
    let name: String
    let value: Double
    let unit: String
    let dailyPercentage: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.sm) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                    .frame(width: 70, height: 70)
                
                Circle()
                    .trim(from: 0, to: min(Double(dailyPercentage) / 100, 1.0))
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 70, height: 70)
                    .rotationEffect(.degrees(-90))
                
                VStack(spacing: 0) {
                    Text("\(Int(value))")
                        .font(NutritionDesign.Typography.headline)
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                    
                    Text(unit)
                        .font(NutritionDesign.Typography.caption2)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
            }
            
            Text(name)
                .font(NutritionDesign.Typography.caption1)
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            Text("\(dailyPercentage)% DV")
                .font(NutritionDesign.Typography.caption2)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Detailed Nutrition Card

struct DetailedNutritionCard: View {
    let food: FoodItem
    let servings: Double
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            Text("Nutrition Facts")
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
            
            VStack(spacing: NutritionDesign.Spacing.xs) {
                NutrientInfoRow(
                    name: "Calories",
                    value: "\(Int(Double(food.calories) * servings))",
                    dailyValue: nil
                )
                
                Divider()
                
                NutrientInfoRow(
                    name: "Total Fat",
                    value: "\(Int(food.fat * servings))g",
                    dailyValue: "\(Int(food.fat * servings / 65 * 100))%"
                )
                
                NutrientInfoRow(
                    name: "Total Carbohydrates",
                    value: "\(Int(food.carbs * servings))g",
                    dailyValue: "\(Int(food.carbs * servings / 250 * 100))%"
                )
                
                NutrientInfoRow(
                    name: "Dietary Fiber",
                    value: "\(Int(food.fiber * servings))g",
                    dailyValue: "\(Int(food.fiber * servings / 25 * 100))%"
                )
                
                NutrientInfoRow(
                    name: "Sugars",
                    value: "\(Int(food.sugar * servings))g",
                    dailyValue: nil
                )
                
                Divider()
                
                NutrientInfoRow(
                    name: "Protein",
                    value: "\(Int(food.protein * servings))g",
                    dailyValue: "\(Int(food.protein * servings / 50 * 100))%"
                )
                
                Divider()
                
                NutrientInfoRow(
                    name: "Sodium",
                    value: "\(Int(food.sodium * servings))mg",
                    dailyValue: "\(Int(food.sodium * servings / 2300 * 100))%"
                )
            }
        }
        .bevelCard()
    }
}

// MARK: - Vitamins Minerals Card

struct VitaminsMineralsCard: View {
    let food: FoodItem
    let servings: Double
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            Text("Vitamins & Minerals")
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: NutritionDesign.Spacing.md) {
                DailyValueIndicator(
                    nutrient: "Vitamin A",
                    value: "\(Int(Double(food.vitaminA) * servings))%",
                    percentage: Int(Double(food.vitaminA) * servings),
                    color: NutritionDesign.Colors.warning
                )
                
                DailyValueIndicator(
                    nutrient: "Vitamin C",
                    value: "\(Int(Double(food.vitaminC) * servings))%",
                    percentage: Int(Double(food.vitaminC) * servings),
                    color: NutritionDesign.Colors.success
                )
                
                DailyValueIndicator(
                    nutrient: "Calcium",
                    value: "\(Int(Double(food.calcium) * servings))%",
                    percentage: Int(Double(food.calcium) * servings),
                    color: NutritionDesign.Colors.info
                )
                
                DailyValueIndicator(
                    nutrient: "Iron",
                    value: "\(Int(Double(food.iron) * servings))%",
                    percentage: Int(Double(food.iron) * servings),
                    color: NutritionDesign.Colors.error
                )
            }
            
            HStack(spacing: NutritionDesign.Spacing.md) {
                DailyValueIndicator(
                    nutrient: "Vitamin D",
                    value: "\(Int(Double(food.vitaminD) * servings))%",
                    percentage: Int(Double(food.vitaminD) * servings),
                    color: NutritionDesign.Colors.breakfast
                )
                
                DailyValueIndicator(
                    nutrient: "Potassium",
                    value: "\(Int(Double(food.potassium) * servings))%",
                    percentage: Int(Double(food.potassium) * servings),
                    color: NutritionDesign.Colors.primary
                )
                
                Spacer()
                Spacer()
            }
        }
        .padding(NutritionDesign.Spacing.md)
        .background(NutritionDesign.Colors.cardBackground)
        .cornerRadius(NutritionDesign.Radius.lg)
        .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
    }
}
