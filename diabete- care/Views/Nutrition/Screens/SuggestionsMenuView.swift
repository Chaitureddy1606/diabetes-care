//
//  SuggestionsMenuView.swift
//  diabete- care
//
//  Meal Suggestions Screen - Enhanced for Diabetes Care
//

import SwiftUI

struct SuggestionsMenuView: View {
    @Bindable var viewModel: NutritionViewModel
    @State private var selectedTags: Set<DietaryTag> = []
    @State private var selectedNutritionMealType: NutritionMealType?
    @State private var selectedGIFilter: GICategory? = nil
    @State private var showDiabeticFriendlyOnly = false
    
    let onMealTap: (SuggestedMeal) -> Void
    let onAddMeal: (SuggestedMeal) -> Void
    
    private var filteredMeals: [SuggestedMeal] {
        var meals = viewModel.suggestedMeals
        
        if let mealType = selectedNutritionMealType {
            meals = meals.filter { $0.mealType == mealType }
        }
        
        if !selectedTags.isEmpty {
            meals = meals.filter { meal in
                !selectedTags.isDisjoint(with: Set(meal.tags))
            }
        }
        
        // GI filter
        if let giFilter = selectedGIFilter {
            meals = meals.filter { $0.giCategory == giFilter }
        }
        
        // Diabetic-friendly filter
        if showDiabeticFriendlyOnly {
            meals = meals.filter { $0.isDiabeticFriendly }
        }
        
        return meals
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: NutritionDesign.Spacing.lg) {
                // GI Filter Section (Most important for diabetics)
                VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                    HStack {
                        Text("Filter by Glycemic Index")
                            .font(NutritionDesign.Typography.footnoteBold)
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                        
                        Spacer()
                        
                        // Diabetic-friendly toggle
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showDiabeticFriendlyOnly.toggle()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: showDiabeticFriendlyOnly ? "heart.fill" : "heart")
                                    .font(.system(size: 12))
                                Text("Diabetic Safe")
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .foregroundColor(showDiabeticFriendlyOnly ? .white : GICategory.low.color)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(showDiabeticFriendlyOnly ? GICategory.low.color : GICategory.low.color.opacity(0.12))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    GIFilterChips(selectedFilter: $selectedGIFilter, showAll: true)
                }
                
                // Meal Type Filter
                VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                    Text("Meal Type")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: NutritionDesign.Spacing.sm) {
                            // All option
                            NutritionMealTypeFilterChip(
                                title: "All",
                                icon: "square.grid.2x2",
                                isSelected: selectedNutritionMealType == nil
                            ) {
                                withAnimation(NutritionDesign.Animation.quick) {
                                    selectedNutritionMealType = nil
                                }
                            }
                            
                            ForEach(NutritionMealType.allCases) { type in
                                NutritionMealTypeFilterChip(
                                    title: type.rawValue,
                                    icon: type.icon,
                                    isSelected: selectedNutritionMealType == type
                                ) {
                                    withAnimation(NutritionDesign.Animation.quick) {
                                        selectedNutritionMealType = type
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    }
                }
                
                // Dietary Tags Filter
                VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                    Text("Dietary Preferences")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    DietaryTagPills(
                        tags: Array(DietaryTag.allCases.prefix(6)),
                        selectedTags: $selectedTags
                    )
                }
                
                // Suggested Meals Grid with GI info
                VStack(spacing: NutritionDesign.Spacing.md) {
                    HStack {
                        Text("Suggested for You")
                            .font(NutritionDesign.Typography.headline)
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                        
                        Spacer()
                        
                        Text("\(filteredMeals.count) meals")
                            .font(NutritionDesign.Typography.caption1)
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                    }
                    .padding(.horizontal, NutritionDesign.Spacing.md)
                    
                    if filteredMeals.isEmpty {
                        EmptyStateView(
                            icon: "fork.knife",
                            title: "No meals found",
                            message: "Try adjusting your filters"
                        )
                        .padding(.vertical, NutritionDesign.Spacing.xxl)
                    } else {
                        // Separate diabetic-friendly from higher GI meals
                        let diabeticFriendlyMeals = filteredMeals.filter { $0.isDiabeticFriendly }
                        let higherGIMeals = filteredMeals.filter { !$0.isDiabeticFriendly }
                        
                        LazyVStack(spacing: NutritionDesign.Spacing.md) {
                            // Diabetic-friendly meals first
                            if !diabeticFriendlyMeals.isEmpty {
                                ForEach(diabeticFriendlyMeals) { meal in
                                    SuggestionDetailCardWithGI(
                                    meal: meal,
                                    onTap: { onMealTap(meal) },
                                    onAdd: { onAddMeal(meal) }
                                    )
                                }
                            }
                            
                            // Higher GI meals with warning
                            if !higherGIMeals.isEmpty && selectedGIFilter != .high {
                                HigherGIMealsWarningSection(
                                    meals: higherGIMeals,
                                    onMealTap: onMealTap,
                                    onAddMeal: onAddMeal
                                )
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
        .navigationTitle("Suggestions")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - Meal Type Filter Chip

struct NutritionMealTypeFilterChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: NutritionDesign.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                
                Text(title)
                    .font(NutritionDesign.Typography.footnote)
            }
            .foregroundColor(isSelected ? .white : NutritionDesign.Colors.textPrimary)
            .padding(.horizontal, NutritionDesign.Spacing.md)
            .padding(.vertical, NutritionDesign.Spacing.sm)
            .background(
                Capsule()
                    .fill(isSelected ? NutritionDesign.Colors.primary : NutritionDesign.Colors.cardBackground)
            )
            .shadow(color: Color.black.opacity(isSelected ? 0 : 0.03), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Suggestion Detail Card (NakaFit Style)

struct SuggestionDetailCard: View {
    let meal: SuggestedMeal
    let onTap: () -> Void
    let onAdd: () -> Void
    
    private var mealImageName: String {
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(meal.name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 0) {
                // Left side - Real food image
                Image(mealImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 140, height: 140)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.leading, 8)
                    .padding(.vertical, 8)
                
                // Right side - Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(meal.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    Text(meal.description)
                        .font(.system(size: 12))
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    // Calorie badge (pink background)
                    Text("\(meal.calories) kcal")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(red: 0.8, green: 0.3, blue: 0.4))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(red: 1.0, green: 0.92, blue: 0.94))
                        .cornerRadius(20)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 156)
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Enhanced Suggestion Card with GI (For Diabetes)

struct SuggestionDetailCardWithGI: View {
    let meal: SuggestedMeal
    let onTap: () -> Void
    let onAdd: () -> Void
    
    private var mealImageName: String {
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(meal.name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    // Left side - Real food image
                    ZStack(alignment: .topLeading) {
                        Image(mealImageName)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 120, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        
                        // GI Badge overlay
                        GIBadgeCompact(gi: meal.glycemicIndex)
                            .padding(6)
                    }
                    .padding(.leading, 10)
                    .padding(.vertical, 10)
                    
                    // Right side - Info
                    VStack(alignment: .leading, spacing: 6) {
                        // Title and diabetic-friendly badge
                        HStack(alignment: .top) {
                            Text(meal.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(NutritionDesign.Colors.textPrimary)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                            
                            if meal.isDiabeticFriendly {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(GICategory.low.color)
                            }
                        }
                        
                        Text(meal.description)
                            .font(.system(size: 11))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                            .lineLimit(2)
                        
                        Spacer()
                        
                        // Bottom row with metrics
                        HStack(spacing: 8) {
                            // Calories
                            MetricPillCompact(
                                value: "\(meal.calories)",
                                unit: "kcal",
                                color: NutritionDesign.Colors.calories
                            )
                            
                            // Net Carbs
                            MetricPillCompact(
                                value: String(format: "%.0f", meal.netCarbs),
                                unit: "net g",
                                color: NutritionDesign.Colors.carbs
                            )
                            
                            // Glycemic Load
                            if let gl = meal.glycemicLoad {
                                MetricPillCompact(
                                    value: String(format: "%.0f", gl),
                                    unit: "GL",
                                    color: meal.giCategory.color
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .background(NutritionDesign.Colors.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(meal.isDiabeticFriendly ? GICategory.low.color.opacity(0.3) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Compact GI Badge

struct GIBadgeCompact: View {
    let gi: Int
    
    private var category: GICategory {
        if gi <= 55 { return .low }
        else if gi <= 69 { return .medium }
        else { return .high }
    }
    
    private var displayIcon: String {
        switch category {
        case .low: return "leaf.fill"
        case .medium: return "exclamationmark.triangle.fill"
        case .high: return "flame.fill"
        case .none: return "circle.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: displayIcon)
                .font(.system(size: 9, weight: .bold))
            Text("GI \(gi)")
                .font(.system(size: 10, weight: .bold))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(category.color)
                .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
        )
    }
}

// MARK: - Compact Metric Pill

struct MetricPillCompact: View {
    let value: String
    let unit: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 2) {
            Text(value)
                .font(.system(size: 11, weight: .semibold))
            Text(unit)
                .font(.system(size: 9))
        }
        .foregroundColor(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.12))
        .cornerRadius(10)
    }
}

// Note: GIFilterChips is defined in NutritionComponents.swift

// MARK: - Higher GI Meals Warning Section

struct HigherGIMealsWarningSection: View {
    let meals: [SuggestedMeal]
    let onMealTap: (SuggestedMeal) -> Void
    let onAddMeal: (SuggestedMeal) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
            // Warning header
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(GICategory.medium.color)
                
                Text("Higher GI Options (Eat in Moderation)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(GICategory.medium.color)
                
                Spacer()
            }
            .padding(.top, NutritionDesign.Spacing.md)
            
            // Warning message
            Text("These meals have higher glycemic impact. Consider smaller portions or pairing with protein/fiber.")
                .font(.system(size: 12))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            // Higher GI meals list
            ForEach(meals) { meal in
                SuggestionDetailCardWithGI(
                    meal: meal,
                    onTap: { onMealTap(meal) },
                    onAdd: { onAddMeal(meal) }
                )
            }
        }
        .padding(NutritionDesign.Spacing.md)
        .background(GICategory.medium.color.opacity(0.06))
        .cornerRadius(NutritionDesign.Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                .stroke(GICategory.medium.color.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(NutritionDesign.Colors.textTertiary)
            
            Text(title)
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Text(message)
                .font(NutritionDesign.Typography.body)
                .foregroundColor(NutritionDesign.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
