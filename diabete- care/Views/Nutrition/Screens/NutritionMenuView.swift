//
//  NutritionMenuView.swift
//  diabete- care
//
//  Main Nutrition Dashboard - Enhanced for Diabetes Care
//

import SwiftUI

struct NutritionMenuView: View {
    @Bindable var viewModel: NutritionViewModel
    let onMealTap: (NutritionMealType) -> Void
    let onAddMeal: (NutritionMealType) -> Void
    let onSeeDetails: () -> Void
    let onStartTracking: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: NutritionDesign.Spacing.lg) {
                // Track Your Nutrition Banner
                NutritionBanner(onStartTap: onStartTracking)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    .padding(.top, NutritionDesign.Spacing.sm)
                
                // Nutritions Overview Section
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "Nutritions Overview",
                        actionTitle: "See Details",
                        action: onSeeDetails
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    // Overview Cards
                    HStack(spacing: NutritionDesign.Spacing.md) {
                        OverviewStatsCard(
                            title: "Calories Count",
                            value: "\(viewModel.todaysCalories)",
                            unit: "kCal",
                            icon: NutritionDesign.Icons.calories,
                            iconColor: NutritionDesign.Colors.calories
                        )
                        
                        OverviewStatsCard(
                            title: "Weight Goal",
                            value: "\(Int(viewModel.dailyGoal.weightGoal))",
                            unit: "kg",
                            icon: NutritionDesign.Icons.scale,
                            iconColor: NutritionDesign.Colors.warning
                        )
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                // My Meals Section
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "My Meals",
                        actionTitle: "See Details",
                        action: onSeeDetails
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    // Meal Type Cards
                    VStack(spacing: NutritionDesign.Spacing.sm) {
                        ForEach(NutritionMealType.allCases) { mealType in
                            let meals = viewModel.getMealsForType(mealType)
                            let totalCalories = meals.reduce(0) { $0 + $1.totalCalories }
                            
                            NutritionMealTypeCard(
                                mealType: mealType,
                                calories: totalCalories,
                                isLogged: !meals.isEmpty,
                                onTap: { onMealTap(mealType) },
                                onAdd: { onAddMeal(mealType) }
                            )
                        }
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                Spacer()
                    .frame(height: NutritionDesign.Spacing.xxl)
            }
        }
        .background(NutritionDesign.Colors.background)
    }
}

// MARK: - Nutrition Menu Scroll View (Extended Version with Diabetes Features)

struct NutritionMenuScrollView: View {
    @Bindable var viewModel: NutritionViewModel
    let onMealTap: (NutritionMealType) -> Void
    let onAddMeal: (NutritionMealType) -> Void
    let onSeeDetails: () -> Void
    let onSuggestionTap: (SuggestedMeal) -> Void
    let onStartTracking: () -> Void
    var onCarbCalculator: (() -> Void)? = nil
    
    var body: some View {
        ScrollView {
            VStack(spacing: NutritionDesign.Spacing.lg) {
                // Track Your Nutrition Banner
                NutritionBanner(onStartTap: onStartTracking)
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    .padding(.top, NutritionDesign.Spacing.sm)
                
                // DIABETES DASHBOARD: Key metrics at a glance
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "Diabetes Dashboard",
                        actionTitle: "Details",
                        action: onSeeDetails
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    // Primary Stats Row: Net Carbs + Calories
                    HStack(spacing: NutritionDesign.Spacing.md) {
                        // Net Carbs Card (Most important for diabetics)
                        NetCarbsStatCard(
                            consumed: viewModel.todaysNetCarbs,
                            goal: viewModel.dailyGoal.netCarbsGoal
                        )
                        
                        // Calories Card
                        OverviewStatsCard(
                            title: "Calories",
                            value: "\(viewModel.todaysCalories)",
                            unit: "kCal",
                            icon: NutritionDesign.Icons.calories,
                            iconColor: NutritionDesign.Colors.calories
                        )
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                // Today's GI Summary Card
                TodaysGISummaryCard(
                    averageGI: viewModel.todaysAverageGI,
                    giCategory: viewModel.todaysGICategory,
                    totalGlycemicLoad: viewModel.todaysGlycemicLoad,
                    totalNetCarbs: viewModel.todaysNetCarbs
                )
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Carb Distribution Card
                CarbDistributionCard(
                    breakfastCarbs: viewModel.getCarbsForMealType(.breakfast),
                    lunchCarbs: viewModel.getCarbsForMealType(.lunch),
                    dinnerCarbs: viewModel.getCarbsForMealType(.dinner),
                    snackCarbs: viewModel.getCarbsForMealType(.snack),
                    dailyGoal: viewModel.dailyGoal.netCarbsGoal
                )
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // Quick Add (Scan actions + Carb Calculator)
                VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                    Text("Quick Actions")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScanActionButtons(
                        onScanMeal: { onStartTracking() },
                        onScanBarcode: { onSeeDetails() },
                        onCarbCalculator: onCarbCalculator
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                // Calorie & Macro Analysis Card
                CalorieAnalysisCard(
                    consumed: viewModel.todaysCalories,
                    goal: viewModel.dailyGoal.calorieGoal,
                    protein: viewModel.todaysProtein,
                    carbs: viewModel.todaysCarbs,
                    fat: viewModel.todaysFat
                )
                .padding(.horizontal, NutritionDesign.Spacing.md)
                
                // My Meals Section with GI Info
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "My Meals",
                        actionTitle: "See Details",
                        action: onSeeDetails
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    // Meal Type Cards with GI and Net Carbs
                    VStack(spacing: NutritionDesign.Spacing.sm) {
                        ForEach(NutritionMealType.allCases) { mealType in
                            let meals = viewModel.getMealsForType(mealType)
                            let totalCalories = meals.reduce(0) { $0 + $1.totalCalories }
                            let totalNetCarbs = meals.reduce(0.0) { $0 + $1.totalNetCarbs }
                            let avgGI = meals.isEmpty ? 0 : meals.reduce(0) { $0 + $1.averageGI } / meals.count
                            let giCategory: GICategory = {
                                if meals.isEmpty || totalNetCarbs == 0 { return .none }
                                switch avgGI {
                                case 0...55: return .low
                                case 56...69: return .medium
                                default: return .high
                                }
                            }()
                            
                            MealCardWithGI(
                                mealType: mealType,
                                calories: totalCalories,
                                netCarbs: totalNetCarbs,
                                giCategory: giCategory,
                                isLogged: !meals.isEmpty,
                                onTap: { onMealTap(mealType) },
                                onAdd: { onAddMeal(mealType) }
                            )
                        }
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                }
                
                // Diabetic-Friendly Suggestions Section
                VStack(spacing: NutritionDesign.Spacing.md) {
                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 14))
                                .foregroundColor(GICategory.low.color)
                            
                            Text("Diabetic-Friendly Meals")
                                .font(NutritionDesign.Typography.headline)
                                .foregroundColor(NutritionDesign.Colors.textPrimary)
                        }
                        
                        Spacer()
                        
                        Button("See All") {
                            onSeeDetails()
                        }
                        .font(NutritionDesign.Typography.caption1)
                        .foregroundColor(NutritionDesign.Colors.primary)
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: NutritionDesign.Spacing.md) {
                            ForEach(viewModel.diabeticFriendlySuggestions) { meal in
                                SuggestionCardWithGI(meal: meal) {
                                    onSuggestionTap(meal)
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                // All Suggestions Section
                VStack(spacing: NutritionDesign.Spacing.md) {
                    NutritionSectionHeader(
                        title: "All Suggestions",
                        actionTitle: "See All",
                        action: onSeeDetails
                    )
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: NutritionDesign.Spacing.md) {
                            ForEach(viewModel.suggestedMeals) { meal in
                                SuggestionCardWithGI(meal: meal) {
                                    onSuggestionTap(meal)
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                Spacer()
                    .frame(height: NutritionDesign.Spacing.xxl)
            }
        }
        .background(NutritionDesign.Colors.background)
    }
}

// MARK: - Suggestion Card with GI Info

struct SuggestionCardWithGI: View {
    let meal: SuggestedMeal
    let onTap: () -> Void
    
    // Get appropriate image from assets
    private var mealImageName: String {
        if !meal.imageName.isEmpty {
            return meal.imageName
        }
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(meal.name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Image with GI badge overlay - positioned top-left for visibility
                ZStack(alignment: .topLeading) {
                    Image(mealImageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 160, height: 110)
                        .clipped()
                    
                    // GI Badge - top left with solid background for visibility
                    GIBadge(giCategory: meal.giCategory, giValue: meal.glycemicIndex, showValue: true, size: .small)
                        .padding(8)
                    
                    // Diabetic-friendly heart indicator - top right
                    if meal.isDiabeticFriendly {
                        HStack {
                            Spacer()
                            Image(systemName: "heart.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.white)
                                .padding(6)
                                .background(
                                    Circle()
                                        .fill(GICategory.low.color)
                                        .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
                                )
                                .padding(8)
                        }
                    }
                }
                
                // Info section
                VStack(alignment: .leading, spacing: 6) {
                    // Name
                    Text(meal.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(1)
                    
                    // Calories and Net Carbs
                    HStack(spacing: 6) {
                        Text("\(meal.calories) kCal")
                            .font(.system(size: 11))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        Text("•")
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                        
                        HStack(spacing: 2) {
                            Text("\(Int(meal.netCarbs))g")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(NutritionDesign.Colors.carbs)
                            Text("net")
                                .font(.system(size: 9))
                                .foregroundColor(NutritionDesign.Colors.textTertiary)
                        }
                    }
                    
                    // Prep time and Low GI badge
                    HStack {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                            Text("\(meal.prepTime) min")
                                .font(.system(size: 10))
                        }
                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                        
                        Spacer()
                        
                        // Low GI badge for diabetic-friendly meals
                        if meal.isDiabeticFriendly {
                            Text("Low GI")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(GICategory.low.color)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(GICategory.low.color.opacity(0.12))
                                .cornerRadius(8)
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
            }
            .frame(width: 160)
            .bevelCard(cornerRadius: 14, padding: 0)
        }
        .buttonStyle(.plain)
    }
}
