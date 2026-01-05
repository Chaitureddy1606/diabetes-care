//
//  SearchMenuView.swift
//  diabete- care
//
//  Food Search Screen - Enhanced for Diabetes Care
//

import SwiftUI

struct SearchMenuView: View {
    @Bindable var viewModel: NutritionViewModel
    @State private var searchText = ""
    @State private var selectedCategory: FoodCategory?
    @State private var selectedGIFilter: GICategory? = nil
    @State private var showDiabeticFriendlyOnly = false
    @State private var isSearching = false
    
    let onFoodTap: (FoodItem) -> Void
    let onScanMeal: () -> Void
    let onScanBarcode: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    private var searchResults: [FoodItem] {
        var results = viewModel.foodItems
        
        // Apply text search
        if !searchText.isEmpty {
            results = viewModel.searchFoods(query: searchText)
        }
        
        // Apply category filter
        if let category = selectedCategory {
            results = results.filter { $0.foodCategory == category }
        }
        
        // Apply GI filter
        if let giFilter = selectedGIFilter {
            results = results.filter { $0.giCategory == giFilter }
        }
        
        // Apply diabetic-friendly filter
        if showDiabeticFriendlyOnly {
            results = results.filter { $0.isDiabeticFriendly }
        }
        
        return results
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search Bar
            NutritionSearchBar(
                text: $searchText,
                placeholder: "Search foods...",
                onSubmit: {
                    if !searchText.isEmpty && !viewModel.recentSearches.contains(searchText) {
                        viewModel.recentSearches.insert(searchText, at: 0)
                        if viewModel.recentSearches.count > 10 {
                            viewModel.recentSearches.removeLast()
                        }
                    }
                }
            )
            .padding(.horizontal, NutritionDesign.Spacing.md)
            .padding(.top, NutritionDesign.Spacing.sm)
            
            ScrollView {
                VStack(spacing: NutritionDesign.Spacing.lg) {
                    
                    // NEW: GI Filter Chips (Always visible for diabetics)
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
                    
                    // Category Quick Select
                    if searchText.isEmpty {
                        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                            Text("Categories")
                                .font(NutritionDesign.Typography.footnoteBold)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                                .padding(.horizontal, NutritionDesign.Spacing.md)
                            
                            CategoryQuickSelect(
                                categories: Array(FoodCategory.allCases),
                                selectedCategory: $selectedCategory
                            )
                        }
                    }
                    
                    // NEW: Diabetic Friendly Picks (When no search/filter active)
                    if searchText.isEmpty && selectedCategory == nil && selectedGIFilter == nil && !showDiabeticFriendlyOnly {
                        DiabeticFriendlyPicksSection(
                            foods: viewModel.diabeticFriendlyFoods,
                            onFoodTap: onFoodTap
                        )
                    }
                    
                    // Quick Actions
                    if searchText.isEmpty && selectedCategory == nil && selectedGIFilter == nil && !showDiabeticFriendlyOnly {
                        VStack(spacing: NutritionDesign.Spacing.md) {
                            Text("Quick Add")
                                .font(NutritionDesign.Typography.footnoteBold)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, NutritionDesign.Spacing.md)
                            
                            ScanActionButtons(
                                onScanMeal: onScanMeal,
                                onScanBarcode: onScanBarcode
                            )
                            .padding(.horizontal, NutritionDesign.Spacing.md)
                        }
                    }
                    
                    // Recent Searches
                    if searchText.isEmpty && !viewModel.recentSearches.isEmpty && selectedCategory == nil && selectedGIFilter == nil && !showDiabeticFriendlyOnly {
                        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                            HStack {
                                Text("Recent Search")
                                    .font(NutritionDesign.Typography.footnoteBold)
                                    .foregroundColor(NutritionDesign.Colors.textSecondary)
                                
                                Spacer()
                                
                                Button("Clear") {
                                    viewModel.recentSearches.removeAll()
                                }
                                .font(NutritionDesign.Typography.caption1)
                                .foregroundColor(NutritionDesign.Colors.primary)
                            }
                            .padding(.horizontal, NutritionDesign.Spacing.md)
                            
                            VStack(spacing: 0) {
                                ForEach(viewModel.recentSearches.prefix(5), id: \.self) { query in
                                    RecentSearchItem(
                                        query: query,
                                        onTap: {
                                            searchText = query
                                        },
                                        onRemove: {
                                            viewModel.recentSearches.removeAll { $0 == query }
                                        }
                                    )
                                    .padding(.horizontal, NutritionDesign.Spacing.md)
                                }
                            }
                        }
                    }
                    
                    // Popular Foods for Diabetics
                    if searchText.isEmpty && selectedCategory == nil && selectedGIFilter == nil && !showDiabeticFriendlyOnly {
                        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                            Text("Popular Low-GI Foods")
                                .font(NutritionDesign.Typography.footnoteBold)
                                .foregroundColor(NutritionDesign.Colors.textSecondary)
                                .padding(.horizontal, NutritionDesign.Spacing.md)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: NutritionDesign.Spacing.sm) {
                                    PopularFoodChip(title: "Salmon", icon: "fish.fill", giCategory: .none) {
                                        searchText = "Salmon"
                                    }
                                    PopularFoodChip(title: "Eggs", icon: "oval.fill", giCategory: .none) {
                                        searchText = "Eggs"
                                    }
                                    PopularFoodChip(title: "Avocado", icon: "leaf.fill", giCategory: .low) {
                                        searchText = "Avocado"
                                    }
                                    PopularFoodChip(title: "Chicken", icon: "bird.fill", giCategory: .none) {
                                        searchText = "Chicken"
                                    }
                                    PopularFoodChip(title: "Lentils", icon: "circle.grid.3x3.fill", giCategory: .low) {
                                        searchText = "Lentil"
                                    }
                                }
                                .padding(.horizontal, NutritionDesign.Spacing.md)
                            }
                        }
                    }
                    
                    // Search Results / Filtered Results
                    if !searchText.isEmpty || selectedCategory != nil || selectedGIFilter != nil || showDiabeticFriendlyOnly {
                        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
                            // Results header with active filters
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(getResultsTitle())
                                        .font(NutritionDesign.Typography.footnoteBold)
                                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                                    
                                    Spacer()
                                    
                                    Text("\(searchResults.count) items")
                                        .font(NutritionDesign.Typography.caption1)
                                        .foregroundColor(NutritionDesign.Colors.textTertiary)
                                }
                                
                                // Active filters display
                                if hasActiveFilters {
                                    ActiveFiltersBar(
                                        selectedCategory: $selectedCategory,
                                        selectedGIFilter: $selectedGIFilter,
                                        showDiabeticFriendlyOnly: $showDiabeticFriendlyOnly
                                    )
                                }
                            }
                            .padding(.horizontal, NutritionDesign.Spacing.md)
                            
                            if searchResults.isEmpty {
                                EmptySearchResultView(query: searchText)
                                    .padding(.vertical, NutritionDesign.Spacing.xl)
                            } else {
                                // Separate high GI foods with warning
                                let lowMediumGIFoods = searchResults.filter { $0.giCategory != .high }
                                let highGIFoods = searchResults.filter { $0.giCategory == .high }
                                
                                LazyVStack(spacing: NutritionDesign.Spacing.sm) {
                                    // Show low/medium GI foods first
                                    ForEach(lowMediumGIFoods) { food in
                                        SearchResultCardWithGI(food: food) {
                                            onFoodTap(food)
                                        }
                                    }
                                    
                                    // High GI Warning Section
                                    if !highGIFoods.isEmpty && selectedGIFilter != .high {
                                        HighGIWarningSection(foods: highGIFoods, onFoodTap: onFoodTap)
                                    }
                                }
                                .padding(.horizontal, NutritionDesign.Spacing.md)
                            }
                        }
                    }
                    
                    Spacer()
                        .frame(height: NutritionDesign.Spacing.xxl)
                }
                .padding(.top, NutritionDesign.Spacing.md)
            }
        }
        .background(NutritionDesign.Colors.background)
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)
    }
    
    private var hasActiveFilters: Bool {
        selectedCategory != nil || selectedGIFilter != nil || showDiabeticFriendlyOnly
    }
    
    private func getResultsTitle() -> String {
        if !searchText.isEmpty {
            return "Search Results"
        }
        if showDiabeticFriendlyOnly {
            return "Diabetic-Friendly Foods"
        }
        if let gi = selectedGIFilter {
            return "\(gi.rawValue) GI Foods"
        }
        if let category = selectedCategory {
            return "\(category.rawValue)"
        }
        return "All Foods"
    }
}

// MARK: - Diabetic Friendly Picks Section

private struct DiabeticFriendlyPicksSection: View {
    let foods: [FoodItem]
    let onFoodTap: (FoodItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14))
                        .foregroundColor(GICategory.low.color)
                    
                    Text("Diabetic-Friendly Picks")
                        .font(NutritionDesign.Typography.footnoteBold)
                        .foregroundColor(NutritionDesign.Colors.textSecondary)
                }
                
                Spacer()
                
                Text("Low GI & Low Carb")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(GICategory.low.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(GICategory.low.color.opacity(0.12))
                    .cornerRadius(10)
            }
            .padding(.horizontal, NutritionDesign.Spacing.md)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(foods.prefix(6)) { food in
                        DiabeticFoodCard(
                            name: food.name,
                            calories: food.calories,
                            netCarbs: food.netCarbs,
                            giCategory: food.giCategory,
                            giValue: food.glycemicIndex,
                            diabeticRating: food.diabeticRating,
                            imageName: nil
                        ) {
                            onFoodTap(food)
                        }
                    }
                }
                .padding(.horizontal, NutritionDesign.Spacing.md)
            }
        }
    }
}

// MARK: - Popular Food Chip (with GI indicator)

private struct PopularFoodChip: View {
    let title: String
    let icon: String
    let giCategory: GICategory
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: NutritionDesign.Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                
                Text(title)
                    .font(NutritionDesign.Typography.caption1)
                
                // GI indicator dot
                Circle()
                    .fill(giCategory.color)
                    .frame(width: 6, height: 6)
            }
            .foregroundColor(NutritionDesign.Colors.textPrimary)
            .padding(.horizontal, NutritionDesign.Spacing.sm)
            .padding(.vertical, NutritionDesign.Spacing.xs)
            .bevelCardSmall()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Active Filters Bar

private struct ActiveFiltersBar: View {
    @Binding var selectedCategory: FoodCategory?
    @Binding var selectedGIFilter: GICategory?
    @Binding var showDiabeticFriendlyOnly: Bool
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                if let category = selectedCategory {
                    ActiveFilterChip(
                        title: category.rawValue,
                        color: NutritionDesign.Colors.primary
                    ) {
                        withAnimation { selectedCategory = nil }
                    }
                }
                
                if let gi = selectedGIFilter {
                    ActiveFilterChip(
                        title: "\(gi.rawValue) GI",
                        color: gi.color
                    ) {
                        withAnimation { selectedGIFilter = nil }
                    }
                }
                
                if showDiabeticFriendlyOnly {
                    ActiveFilterChip(
                        title: "Diabetic Safe",
                        color: GICategory.low.color
                    ) {
                        withAnimation { showDiabeticFriendlyOnly = false }
                    }
                }
                
                // Clear all
                if selectedCategory != nil || selectedGIFilter != nil || showDiabeticFriendlyOnly {
                    Button {
                        withAnimation {
                            selectedCategory = nil
                            selectedGIFilter = nil
                            showDiabeticFriendlyOnly = false
                        }
                    } label: {
                        Text("Clear All")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(NutritionDesign.Colors.primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct ActiveFilterChip: View {
    let title: String
    let color: Color
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
            
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
            }
            .buttonStyle(.plain)
        }
        .foregroundColor(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.12))
        .cornerRadius(12)
    }
}

// MARK: - Search Result Card with GI (Enhanced)

struct SearchResultCardWithGI: View {
    let food: FoodItem
    let onTap: () -> Void
    
    // Use real food images from assets based on food name/category
    private var mealImageName: String {
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(food.name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Real food image from assets with GI badge
                ZStack(alignment: .topLeading) {
                    Image(mealImageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // Small GI indicator badge
                    GIBadge(giCategory: food.giCategory, giValue: food.glycemicIndex, showValue: food.glycemicIndex > 0, size: .small)
                        .scaleEffect(0.85)
                        .offset(x: -4, y: -4)
                }
                
                // Info
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(food.name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(NutritionDesign.Colors.textPrimary)
                            .lineLimit(1)
                        
                        // Diabetic-friendly indicator
                        if food.isDiabeticFriendly {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 10))
                                .foregroundColor(GICategory.low.color)
                        }
                    }
                    
                    // Calories and Net Carbs (most important for diabetics)
                    HStack(spacing: 8) {
                        Text("\(food.calories) kCal")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(NutritionDesign.Colors.calories)
                        
                        Text("•")
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                        
                        // Net carbs (highlighted for diabetics)
                        HStack(spacing: 2) {
                            Text("\(Int(food.netCarbs))g")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(NutritionDesign.Colors.carbs)
                            Text("net carbs")
                                .font(.system(size: 10))
                                .foregroundColor(NutritionDesign.Colors.textTertiary)
                        }
                    }
                    
                    // Diabetic-friendly badge if applicable
                    if food.isDiabeticFriendly {
                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 9))
                            Text("Diabetic Friendly")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(GICategory.low.color)
                    }
                }
                
                Spacer()
                
                // Add button with filled circle
                ZStack {
                    Circle()
                        .fill(NutritionDesign.Colors.primary)
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .bevelCard(cornerRadius: 14, padding: 12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Macro Mini Bar

private struct MacroMiniBar: View {
    let value: Double
    let maxValue: Double
    let color: Color
    
    private var width: CGFloat {
        let ratio = min(value / maxValue, 1.0)
        return CGFloat(ratio) * 24 + 8
    }
    
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: width, height: 4)
            .cornerRadius(2)
    }
}

// MARK: - Popular Search Chip

struct PopularSearchChip: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: NutritionDesign.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 12))
            
            Text(title)
                .font(NutritionDesign.Typography.caption1)
        }
        .foregroundColor(NutritionDesign.Colors.textPrimary)
        .padding(.horizontal, NutritionDesign.Spacing.sm)
        .padding(.vertical, NutritionDesign.Spacing.xs)
        .bevelCardSmall()
    }
}

// MARK: - Trending Search Item

struct TrendingSearchItem: View {
    let title: String
    let count: Int
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(NutritionDesign.Typography.body)
                    .foregroundColor(NutritionDesign.Colors.textPrimary)
                
                Text("\(count) people searched")
                    .font(NutritionDesign.Typography.caption1)
                    .foregroundColor(NutritionDesign.Colors.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "arrow.up.right")
                .font(.system(size: 14))
                .foregroundColor(NutritionDesign.Colors.primary)
        }
        .padding(NutritionDesign.Spacing.md)
        .background(NutritionDesign.Colors.cardBackground)
        .cornerRadius(NutritionDesign.Radius.md)
    }
}

// MARK: - Search Result Card (NakaFit Style with Real Images)

struct SearchResultCard: View {
    let food: FoodItem
    let onTap: () -> Void
    
    // Use real food images from assets based on food name/category
    private var mealImageName: String {
        let images = ["MealSalad", "MealShrimp", "MealChicken", "MealKeto"]
        return images[abs(food.name.hashValue) % images.count]
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Real food image from assets
                Image(mealImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                // Info
                VStack(alignment: .leading, spacing: 6) {
                    Text(food.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(NutritionDesign.Colors.textPrimary)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        Text("\(food.calories) kCal")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(NutritionDesign.Colors.calories)
                        
                        Text("•")
                            .foregroundColor(NutritionDesign.Colors.textTertiary)
                        
                        Text("\(Int(food.servingSize))\(food.servingUnit)")
                            .font(.system(size: 13))
                            .foregroundColor(NutritionDesign.Colors.textSecondary)
                    }
                    
                    // Colorful macro bar
                    HStack(spacing: 2) {
                        Rectangle()
                            .fill(NutritionDesign.Colors.protein)
                            .frame(width: 30, height: 4)
                            .cornerRadius(2)
                        Rectangle()
                            .fill(NutritionDesign.Colors.carbs)
                            .frame(width: 40, height: 4)
                            .cornerRadius(2)
                        Rectangle()
                            .fill(NutritionDesign.Colors.fat)
                            .frame(width: 20, height: 4)
                            .cornerRadius(2)
                    }
                }
                
                Spacer()
                
                // Add button with circle background
                ZStack {
                    Circle()
                        .stroke(NutritionDesign.Colors.primary.opacity(0.3), lineWidth: 1.5)
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(NutritionDesign.Colors.primary)
                }
            }
            .bevelCard()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Empty Search Result View

struct EmptySearchResultView: View {
    let query: String
    
    var body: some View {
        VStack(spacing: NutritionDesign.Spacing.md) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(NutritionDesign.Colors.textTertiary)
            
            Text("No results found")
                .font(NutritionDesign.Typography.headline)
                .foregroundColor(NutritionDesign.Colors.textPrimary)
            
            Text("We couldn't find any foods matching \"\(query)\"")
                .font(NutritionDesign.Typography.body)
                .foregroundColor(NutritionDesign.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Text("Try a different search term or scan a barcode")
                .font(NutritionDesign.Typography.caption1)
                .foregroundColor(NutritionDesign.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(NutritionDesign.Spacing.xl)
    }
}

// MARK: - High GI Warning Section

struct HighGIWarningSection: View {
    let foods: [FoodItem]
    let onFoodTap: (FoodItem) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: NutritionDesign.Spacing.sm) {
            // Warning header
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(GICategory.high.color)
                
                Text("High GI Foods (Limit These)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(GICategory.high.color)
                
                Spacer()
            }
            .padding(.top, NutritionDesign.Spacing.md)
            
            // Warning message
            Text("These foods can spike blood sugar quickly. Eat in moderation.")
                .font(.system(size: 12))
                .foregroundColor(NutritionDesign.Colors.textSecondary)
            
            // High GI foods list
            ForEach(foods) { food in
                SearchResultCardWithGI(food: food) {
                    onFoodTap(food)
                }
            }
        }
        .padding(NutritionDesign.Spacing.md)
        .background(GICategory.high.color.opacity(0.06))
        .cornerRadius(NutritionDesign.Radius.md)
        .overlay(
            RoundedRectangle(cornerRadius: NutritionDesign.Radius.md)
                .stroke(GICategory.high.color.opacity(0.2), lineWidth: 1)
        )
    }
}
