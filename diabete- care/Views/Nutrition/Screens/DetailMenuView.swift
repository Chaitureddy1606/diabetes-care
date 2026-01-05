//
//  DetailMenuView.swift
//  diabete- care
//
//  Meal Detail with Nutrition Info - Enhanced for Diabetes Care
//

import SwiftUI

struct DetailMenuView: View {
    let meal: SuggestedMeal
    let onAddToMeal: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Hero Image - Full width, edge-to-edge (like image 4)
                ZStack(alignment: .topTrailing) {
                Image("FoodDetailPlate")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                        .frame(height: 380)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    
                    // GI Badge overlay
                    GIBadge(giCategory: meal.giCategory, giValue: meal.glycemicIndex, showValue: true, size: .large)
                        .padding(16)
                        .padding(.top, 50)
                }
                
                // Content
                VStack(spacing: 16) {
                    // Title and Calorie
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                            Text(meal.name)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(NutritionDesign.Colors.textPrimary)
                                
                                // Diabetic rating badge
                                DiabeticFriendlyBadge(rating: meal.diabeticRating, style: .pill)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(meal.calories)")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(NutritionDesign.Colors.primary)
                                Text("kCal")
                                    .font(.system(size: 12))
                                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                            }
                        }
                        
                        Text(meal.description)
                            .font(.system(size: 14))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        // Tags and time
                        HStack(spacing: 8) {
                            ForEach(meal.tags) { tag in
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
                                Text("\(meal.prepTime) min")
                                    .font(.system(size: 13))
                            }
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Diabetes Carb Info Card (NEW)
                    MealDiabetesCarbInfoCard(meal: meal)
                        .padding(.horizontal, 16)
                    
                    // Nutrition Facts Card with real meal data
                    NutritionFactsCard(
                        calories: meal.calories,
                        protein: meal.protein,
                        carbs: meal.carbs,
                        fat: meal.fat,
                        fiber: meal.fiber
                    )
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
                    onAddToMeal()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(NutritionDesign.Colors.cardBackground)
        }
    }
}

// MARK: - Meal Diabetes Carb Info Card

struct MealDiabetesCarbInfoCard: View {
    let meal: SuggestedMeal
    
    var body: some View {
        VStack(spacing: 14) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 18))
                        .foregroundColor(meal.diabeticRating.color)
                    
                    Text("Diabetes Info")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                }
                
                Spacer()
                
                GIBadge(giCategory: meal.giCategory, giValue: meal.glycemicIndex, showValue: true, size: .medium)
            }
            
            // Main stats
            HStack(spacing: 0) {
                // Net Carbs
                VStack(spacing: 4) {
                    Text("\(Int(meal.netCarbs))")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.carbs)
                    
                    Text("Net Carbs (g)")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 45)
                
                // GI Value
                VStack(spacing: 4) {
                    Text(meal.glycemicIndex > 0 ? "\(meal.glycemicIndex)" : "--")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(meal.giCategory.color)
                    
                    Text("GI Value")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                Rectangle()
                    .fill(NutritionDesign.Colors.border)
                    .frame(width: 1, height: 45)
                
                // Glycemic Load
                VStack(spacing: 4) {
                    let gl = meal.glycemicIndex > 0 ? (Double(meal.glycemicIndex) * meal.netCarbs) / 100.0 : 0
                    Text(gl > 0 ? "\(Int(gl))" : "--")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(NutritionDesign.Colors.primary)
                    
                    Text("GL Value")
                        .font(.system(size: 11))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
            
            Divider()
            
            // Carb breakdown
            HStack {
                Text("Total Carbs: \(Int(meal.carbs))g")
                    .font(.system(size: 12))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                
                Text("−")
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
                
                Text("Fiber: \(Int(meal.fiber))g")
                    .font(.system(size: 12))
                    .foregroundColor(NutritionDesign.Colors.fiber)
                
                Text("=")
                    .foregroundColor(NutritionDesign.Colors.textTertiary)
                
                Text("\(Int(meal.netCarbs))g net")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(NutritionDesign.Colors.carbs)
            }
            
            // GI explanation banner
            HStack(spacing: 10) {
                Image(systemName: meal.giCategory.icon)
                    .font(.system(size: 16))
                    .foregroundColor(meal.giCategory.color)
                
                Text(meal.giCategory.description)
                    .font(.system(size: 12))
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                
                Spacer()
            }
            .padding(10)
            .background(meal.giCategory.color.opacity(0.08))
            .cornerRadius(8)
        }
        .bevelCard()
    }
}

// MARK: - Detail Vitamins Card (NakaFit Style)

struct DetailVitaminsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Vitamins & Minerals")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            // First row of 4 vitamins
            HStack(spacing: 0) {
                DetailVitaminItem(name: "Vitamin A", percentage: 15, color: Color.orange)
                Spacer()
                DetailVitaminItem(name: "Vitamin C", percentage: 50, color: Color.yellow)
                Spacer()
                DetailVitaminItem(name: "Calcium", percentage: 8, color: Color.blue)
                Spacer()
                DetailVitaminItem(name: "Iron", percentage: 30, color: Color.red)
            }
            
            // Second row
            HStack(spacing: 0) {
                DetailVitaminItem(name: "Vitamin D", percentage: 0, color: Color.purple.opacity(0.5))
                Spacer()
                DetailVitaminItem(name: "Vitamin B12", percentage: 0, color: Color.green.opacity(0.5))
                Spacer()
                Spacer()
                Spacer()
            }
        }
        .bevelCard()
    }
}

// MARK: - Detail Vitamin Item

struct DetailVitaminItem: View {
    let name: String
    let percentage: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 4)
                    .frame(width: 50, height: 50)
                
                Circle()
                    .trim(from: 0, to: CGFloat(percentage) / 100)
                    .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(-90))
                
                Text("\(percentage)%")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
            }
            
            Text("\(percentage)%")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Text(name)
                .font(.system(size: 10))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
        }
        .frame(width: 70)
    }
}

// MARK: - Nutrition Facts Card

struct NutritionFactsCard: View {
    let calories: Int
    let protein: Double
    let carbs: Double
    let fat: Double
    let fiber: Double
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            Text("Nutrition Facts")
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Macro circles
            HStack(spacing: NutritionDesign.Spacing.xl) {
                MacroCircle(
                    name: "Protein",
                    value: protein,
                    unit: "g",
                    color: NutritionDesign.Colors.protein,
                    percentage: Int(protein / 50 * 100)
                )
                
                MacroCircle(
                    name: "Carbs",
                    value: carbs,
                    unit: "g",
                    color: NutritionDesign.Colors.carbs,
                    percentage: Int(carbs / 250 * 100)
                )
                
                MacroCircle(
                    name: "Fat",
                    value: fat,
                    unit: "g",
                    color: NutritionDesign.Colors.fat,
                    percentage: Int(fat / 65 * 100)
                )
                
                MacroCircle(
                    name: "Fiber",
                    value: fiber,
                    unit: "g",
                    color: NutritionDesign.Colors.fiber,
                    percentage: Int(fiber / 25 * 100)
                )
            }
            
            Divider()
            
            // Detailed breakdown
            VStack(spacing: NutritionDesign.Spacing.xs) {
                NutrientInfoRow(name: "Calories", value: "\(calories) kCal", dailyValue: nil)
                NutrientInfoRow(name: "Total Fat", value: "\(Int(fat))g", dailyValue: "\(Int(fat/65*100))% DV")
                NutrientInfoRow(name: "Total Carbohydrates", value: "\(Int(carbs))g", dailyValue: "\(Int(carbs/250*100))% DV")
                NutrientInfoRow(name: "Dietary Fiber", value: "\(Int(fiber))g", dailyValue: "\(Int(fiber/25*100))% DV")
                NutrientInfoRow(name: "Protein", value: "\(Int(protein))g", dailyValue: "\(Int(protein/50*100))% DV")
            }
        }
        .bevelCard()
    }
}

// MARK: - Macro Circle

struct MacroCircle: View {
    let name: String
    let value: Double
    let unit: String
    let color: Color
    let percentage: Int
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.xs) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 5)
                    .frame(width: 56, height: 56)
                
                Circle()
                    .trim(from: 0, to: min(Double(percentage) / 100, 1.0))
                    .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .frame(width: 56, height: 56)
                    .rotationEffect(.degrees(-90))
                
                Text("\(Int(value))")
                    .font(NutritionDesign.Typography.footnoteBold)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
            }
            
            Text(name)
                .font(NutritionDesign.Typography.caption2)
                .foregroundColor(NutritionDesign.Colors.textSecondary)
        }
    }
}
